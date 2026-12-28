# frozen_string_literal: true

require_relative "reruns"
require_relative "take_back_cause"

module Cutter
  module BuildCop
    class RunOutcome
      def initialize(failure)
        @failure = failure
        @again = (Reruns.new(failure).decision if failure.run.failed?)
      end

      def step
        # The step that runs the jobs again, or else the one that the block gives
        # for why the version goes.
        rerun || yield(cause)
      end

      def rerun = (@again if @again&.acts?)

      def spent?
        # Reruns that didn't help end with a report.
        @again&.stops? || false
      end

      def failed_twice? = @again ? false : @failure.run.failed?

      private

      def cause
        run = @failure.run
        return TakeBackCause.ended(run) unless run.failed?

        spent? ? TakeBackCause.spent(@failure) : TakeBackCause.failed(@failure)
      end
    end
  end
end
