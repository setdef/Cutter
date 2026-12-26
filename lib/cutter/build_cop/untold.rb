# frozen_string_literal: true

require_relative "cut_short"
require_relative "report"
require_relative "rerun"
require_relative "reruns"
require_relative "unplaced"

module Cutter
  module BuildCop
    class Untold
      RESULT = "so the build cop can't tell whether that commit fails it, and reverts nothing."

      def initialize(trial, run, jobs, failure)
        @trial = trial
        @run = run
        @jobs = jobs
        @failure = failure
      end

      def decision
        step = Reruns.new(placed).decision unless @jobs.final?
        step || settled
      end

      private

      def placed = @failure.before(@run.placed(@trial.branch.place))

      def settled
        stall = [Unplaced.new(@jobs.stranded, @failure.runner_wait), CutShort.new(@jobs.canceled)].find(&:any?)
        return unrun unless stall
        return Rerun.new(placed) unless stall.over?(@run)

        # The report says where the trial ran itself.
        Report.new(@failure.before(@run), "#{stall} #{@trial.branch.place}, #{RESULT} It runs such a job again only " \
                                          "#{stall.limits}.")
      end

      def unrun
        # A rerun runs no job that GitHub skips for its `if:`, or that the
        # workflow lacks at this commit.
        Report.new(@failure, "Its job #{@jobs.unrun} didn't run in #{@run}, #{@trial.branch.place}, #{RESULT}")
      end
    end
  end
end
