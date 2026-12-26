# frozen_string_literal: true

require_relative "report"
require_relative "rerun"
require_relative "reruns"
require_relative "stalled"

module Cutter
  module BuildCop
    class Untold
      def initialize(trial, run, jobs, steps)
        @trial = trial
        @run = run
        @jobs = jobs
        @steps = steps
      end

      def decision
        step = Reruns.new(placed).decision unless @jobs.final?
        step ? beside(step) : settled
      end

      private

      def failure = @steps.failure

      def place = @trial.branch.place

      def beside(step) = step.acts? && @jobs.failed? ? @steps.beside(step, placed) : step

      def placed = failure.before(@run.placed(place))

      def settled
        stall = Stalled.in(@jobs, failure.guarded.runner_wait)
        return unrun unless stall

        # The report says where the trial ran itself.
        stall.over?(@run) ? Report.new(failure.before(@run), stall.at(place)) : Rerun.new(placed)
      end

      def unrun
        # A rerun runs no job that GitHub skips for its `if:`, or that the
        # workflow lacks at this commit.
        Report.new(failure, "Its job #{@jobs.unrun} didn't run in #{@run}, #{place}, #{Stalled::RESULT}")
      end
    end
  end
end
