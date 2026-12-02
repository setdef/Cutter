# frozen_string_literal: true

require_relative "report"
require_relative "rerun"
require_relative "reruns"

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
        return Rerun.new(@failure) if @failure.run.attempts < Reruns::ATTEMPTS

        Report.new(@failure, "#{jobs} never got a runner, which is not a failure of any commit, so the build cop " \
                             "reverts nothing, and it runs a run's failed jobs again only until the run has " \
                             "#{Reruns::ATTEMPTS} attempts.")
      end
    end
  end
end
