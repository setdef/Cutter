# frozen_string_literal: true

require_relative "bisection"
require_relative "reach"
require_relative "report"

module Cutter
  module BuildCop
    class Unbranchable
      def initialize(failure, suspects, trials)
        @failure = failure
        @suspects = suspects
        @trials = trials
      end

      def decision
        reach = Reach.new(@failure.workflow_files, @suspects + @failure.later)
        trials = reach.trials(@trials)
        trials ? Bisection.new(@failure, @suspects, trials).decision : Report.new(@failure, refused(reach.barrier))
      end

      private

      def refused(barrier)
        "It tested #{@suspects.size} commits since the last passing run, and #{barrier}, so a `bisect/` " \
          "branch at a commit before it would hold a workflow file that #{@failure.shown_branch} doesn't, and GitHub " \
          "refuses to make such a branch with the run's token. The build cop doesn't bisect them."
      end
    end
  end
end
