# frozen_string_literal: true

require_relative "trial_jobs"
require_relative "untold"

module Cutter
  module BuildCop
    class Tried
      def initialize(trial, run, github, wanted)
        @trial = trial
        @run = run
        @wanted = wanted
        @jobs = TrialJobs.new(run, github, wanted)
      end

      def verdict
        return :fails if failed?

        # A trial whose failed jobs may pass on a rerun, or that didn't run a
        # job that failed on the branch, says nothing of the commit.
        passed? ? :passes : :untold
      end

      def pending(failure, _suspects) = Untold.new(@trial, @run, @jobs, failure).decision

      private

      def failed?
        # A job that failed on the branch and again in a rerun on the trial
        # says the commit fails as the branch did. A run that never started
        # failed no job, so a trial repeats it only by not starting either.
        @wanted.started? ? @jobs.final? && @jobs.failed? : !@jobs.started?
      end

      def passed? = !@wanted.started? || (@jobs.final? && @jobs.seen?)
    end
  end
end
