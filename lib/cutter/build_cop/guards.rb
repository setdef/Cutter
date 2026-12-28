# frozen_string_literal: true

require_relative "guard"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Guards
      # How the name of a release branch starts.
      LINE = "release/"

      def initialize(guarded, now)
        @guarded = guarded
        @wait = RunnerWait.new(now)
      end

      def of(pushed, batched, github)
        kept(batched.names | pushed.names, github).map do |name|
          Guard.new(pushed.branch(name, @wait), batched.branch(name, @wait))
        end
      end

      private

      def kept(names, github)
        # GitHub goes on listing the runs of a release branch that somebody
        # deleted, and a step for it would fail the run or make it again.
        lines, others = names.select { @guarded.include?(it) }.partition { it.start_with?(LINE) }
        lines &= github.line_tips("").keys if lines.any?
        (lines + others).sort
      end
    end
  end
end
