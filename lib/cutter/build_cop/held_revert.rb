# frozen_string_literal: true

require_relative "clear"

module Cutter
  module BuildCop
    class HeldRevert
      def initialize(failure, revert)
        @failure = failure
        @revert = revert
      end

      def decision
        tip = @failure.later.fetch(-1)
        tested?(tip) ? Clear.new(guarded.name, "#{said} leaves it alone.") : untested(tip)
      end

      private

      def guarded = @failure.guarded

      def tested?(tip) = guarded.runs.any? { it.commit == tip.sha }

      def untested(tip)
        # A run that the build cop started right after its revert can test
        # the commit before the revert, which leaves the tip with no run.
        guarded.class::UNTESTED.new(guarded.name, "#{said} reverts nothing.", tip)
      end

      def said
        "#{@failure.run} #{@failure.red_jobs.outcome}, and #{@failure.shown_branch} holds #{@revert.short}, which " \
          "reverts a commit it tested, so the build cop"
      end
    end
  end
end
