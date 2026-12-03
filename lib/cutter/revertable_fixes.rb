# frozen_string_literal: true

module Cutter
  class RevertableFixes
    def initialize(line, commits, carrier)
      @line = line
      @commits = commits
      @carrier = carrier
    end

    def left?(carried)
      # The commits above the last passing run are those from the tip down to
      # the first that passed, and all of them when none did, since the line
      # began at a release.
      above = @commits.reverse.take_while { tested(it) != :passed }
      undone = above.flat_map(&:named)
      above.any? { it.message.match?(carried) && !undone.include?(it.sha) }
    end

    private

    def tested(commit) = @carrier.github.tested(@carrier.workflow, @line.branch, commit.sha)
  end
end
