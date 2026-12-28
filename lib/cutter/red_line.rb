# frozen_string_literal: true

require_relative "line_concerns"
require_relative "line_outcome"
require_relative "revertable_fixes"

module Cutter
  class RedLine
    # The line that `git cherry-pick -x` adds to a commit's message.
    PICKED = /^\(cherry picked from commit (\h{40})\)$/

    def initialize(line, released, carrier)
      @line = line
      @fixes = RevertableFixes.new(line, carrier.github.commits(released.commit, line.branch), carrier)
    end

    def outcome
      # The build cop takes back Cutter's commit for the release first, and
      # then the fix that broke the line, over several runs. It files an issue
      # itself when it can't.
      @fixes.left?(PICKED) ? waiting : broken
    end

    private

    def failed = "The run on #{@line.short}, the tip of #{@line}, failed"

    def waiting
      UnsettledNotice.new(@line, "#{failed}, and the build cop has a fix there left to revert, so Cutter brings no " \
                                 "other fix there until a run on it passes.")
    end

    def broken
      summary = "#{failed}. Cutter brings no fix to #{@line} until a run on its tip passes."
      LineWarning.new(@line, summary, LineConcerns.red(@line, summary))
    end
  end
end
