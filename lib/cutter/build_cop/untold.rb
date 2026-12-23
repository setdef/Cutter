# frozen_string_literal: true

require_relative "report"
require_relative "rerun"
require_relative "reruns"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Untold
      def initialize(trial, run, jobs, failure)
        @trial = trial
        @run = run
        @jobs = jobs
        @failure = failure
      end

      def decision
        # A rerun runs no job that GitHub skips for its `if:`, or that the
        # workflow lacks at this commit.
        @jobs.final? && @jobs.stranded.none? ? Report.new(@failure, unrun) : stalled
      end

      private

      def stalled
        # The report of a stranded job says where the trial ran itself.
        placed = @failure.before(@run.placed(@trial.place))
        # A rerun that ended gets here only for want of a runner, and a trial
        # reports that in its own words, not the branch's.
        step = Reruns.new(placed).decision unless @run.rerun?
        step || retried(placed) || Report.new(@failure.before(@run), unplaced)
      end

      def retried(failure)
        # A job that never got a runner gets the reruns it gets on the branch.
        Rerun.new(failure) unless failure.runner_wait.over?(@run)
      end

      def unplaced
        "Its job #{@jobs.stranded} never got a runner #{@trial.place}, #{result} It runs such a job again only " \
          "#{RunnerWait::LIMITS}."
      end

      def unrun = "Its job #{@jobs.unrun} didn't run in #{@run}, #{@trial.place}, #{result}"

      def result = "so the build cop can't tell whether that commit fails it, and reverts nothing."
    end
  end
end
