# frozen_string_literal: true

require_relative "job_again"
require_relative "looks"
require_relative "rerun"

module Cutter
  module BuildCop
    class Answered
      def initialize(trial, shown, answer)
        @trial = trial
        @shown = shown
        @answer = answer
      end

      def run = @answer.run

      def verdict = @answer.verdict

      def going? = !run.ended?

      def surplus = verdict == :passes && going? ? [@trial] : []

      def passes = @shown.passes

      def failed = @answer.failed

      def lacking
        # A run that was canceled lists none of the jobs it didn't come to.
        failed.named([])
      end

      def fault = "fails #{failed} too in #{run}"

      def looks = Looks.new(@trial, run, @answer)

      def unpassed(retrial) = verdict == :fails ? retrial.lasting(self) : pending(retrial.steps)

      def pending(steps)
        run = self.run
        return steps.stop(run, @trial) if going?

        Rerun.new(steps.failure.before(run.placed(@trial.branch.place)))
      end

      def short = @trial.branch.short

      def spent? = false

      def again(jobs) = JobAgain.new(@shown, short, jobs)
    end
  end
end
