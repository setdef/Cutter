# frozen_string_literal: true

require_relative "job_again"
require_relative "rounds"
require_relative "trial_jobs"
require_relative "untold"

module Cutter
  module BuildCop
    class Tried
      def initialize(trial, shown, wanted)
        @trial = trial
        @shown = shown
        @wanted = wanted
        @jobs = TrialJobs.new(shown, wanted)
      end

      def run = @shown.run

      def verdict
        return :fails if failed?

        # A trial whose failed jobs may pass on a rerun, or that didn't run a
        # job that failed on the branch, says nothing of the commit.
        passed? ? :passes : :untold
      end

      def going? = false

      def pending(steps) = Untold.new(@trial, run, @jobs, steps).decision

      def unpassed(retrial)
        return retrial.lasting(self) if failed?

        @jobs.missing? ? retrial.unrun(self) : pending(retrial.steps)
      end

      def passes = @shown.passes

      def failed = @jobs.failed

      def ended = @shown.ended(@wanted.failed)

      def short = @trial.branch.short

      def placed = run.placed(@trial.branch.place)

      def spent?(jobs) = Rounds.new(@shown, jobs).over?

      def again(jobs) = JobAgain.new(@shown, short, jobs)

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
