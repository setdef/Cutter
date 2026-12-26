# frozen_string_literal: true

require_relative "blocked"
require_relative "fault"
require_relative "job_again"
require_relative "looks"
require_relative "rerun_limit"
require_relative "trial_jobs"
require_relative "untold"
require_relative "verdict"

module Cutter
  module BuildCop
    class Tried
      def initialize(trial, shown, wanted)
        @trial = trial
        @shown = shown
        @jobs = TrialJobs.new(shown, wanted)
        @verdict = Verdict.new(@jobs, wanted)
      end

      def run = @shown.run

      def verdict
        return :fails if @verdict.fails?

        # A trial whose failed jobs may pass on a rerun, or that didn't run a
        # job that failed on the branch, says nothing of the commit.
        @verdict.passes? ? :passes : :untold
      end

      def going? = false

      def surplus = []

      def pending(steps)
        (blocked? ? Blocked.new(steps.failure, self) : Untold.new(@trial, run, @jobs, steps)).decision
      end

      def unpassed(retrial)
        return retrial.lasting(self) if @verdict.fails? || blocked?

        @verdict.missing? ? retrial.unrun(self) : pending(retrial.steps)
      end

      def passes = @shown.passes

      def failed = @jobs.failed

      def fault = Fault.new(@shown, @jobs).to_s

      def looks = (@jobs.started? ? Looks : Looks::Anew).new(@trial, run, Fault.new(@shown, @jobs))

      def short = @trial.branch.short

      def spent? = RerunLimit.spent?(run)

      def again(jobs) = JobAgain.new(@shown, short, jobs)

      private

      def blocked?
        # GitHub doesn't say why it skipped a job. In a run that failed, a job
        # that this one needs may have.
        run.failed? && @verdict.missing?
      end
    end
  end
end
