# frozen_string_literal: true

require_relative "report"
require_relative "rerun"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Runnerless
      def self.all?(jobs)
        names = jobs.names
        names.any? && jobs.stranded.names == names
      end

      def initialize(failure)
        @failure = failure
      end

      def decision
        # A job that never got a runner ran none of the commit's code, so its
        # failure is no commit's.
        return Rerun.new(@failure) unless @failure.guarded.runner_wait.over?(@failure.run)

        Report.new(@failure, "#{@failure.red_jobs} never got a runner, which is not a failure of any commit, so the " \
                             "build cop reverts nothing, and it runs such a run's failed jobs again only " \
                             "#{RunnerWait::LIMITS}.")
      end
    end
  end
end
