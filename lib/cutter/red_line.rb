# frozen_string_literal: true

require_relative "line_concerns"
require_relative "line_outcome"

module Cutter
  class RedLine
    # The line that `git cherry-pick -x` adds to a commit's message.
    PICKED = /^\(cherry picked from commit (\h{40})\)$/

    def initialize(line, released, carrier)
      @line = line
      @commits = carrier.github.commits(released.commit, line.branch)
    end

    def outcome
      return broken if @commits.empty?

      tip = @commits.fetch(-1)
      return waiting(tip) if tip.message.match?(PICKED)

      reverts_carried?(tip) ? reverted : broken
    end

    private

    def reverts_carried?(tip) = @commits.any? { tip.names?(it) && it.message.match?(PICKED) }

    def failed = "The CI run on #{@line.short}, the tip of #{@line}, failed."

    def reverted
      # The build cop's revert of a fix that failed there puts the line back
      # as it was, and its CI run tells whether it passes.
      UnsettledNotice.new(@line, "#{failed} Its tip reverts a fix Cutter carried, so Cutter carries no fix " \
                                 "there until a run on it passes.")
    end

    def waiting(tip)
      summary = "#{failed} Its tip is #{tip.subject}, a fix Cutter carried, which waits for the build cop to " \
                "revert it, so Cutter carries no other fix there until then."
      LineWarning.new(@line, summary, LineConcerns.waiting(@line, summary))
    end

    def broken
      summary = "#{failed} Cutter carries no fix onto #{@line} until a run on its tip passes."
      LineWarning.new(@line, summary, LineConcerns.red(@line, summary))
    end
  end
end
