# frozen_string_literal: true

require_relative "report"

module Cutter
  module BuildCop
    class Runnerless
      def initialize(failure)
        @failure = failure
      end

      def decision
        jobs = @failure.red_jobs
        # A job that never got a runner ran none of the commit's code, so its
        # failure is no commit's.
        return unless jobs.runnerless?

        Report.new(@failure, "#{jobs} never got a runner, which is not a failure of any commit, so the build cop " \
                             "reverts nothing. Run the failed jobs again.")
      end
    end
  end
end
