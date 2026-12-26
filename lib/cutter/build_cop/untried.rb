# frozen_string_literal: true

require_relative "job_list"
require_relative "report"
require_relative "rerun_limit"
require_relative "try_again"

module Cutter
  module BuildCop
    class Untried
      # @dynamic trial, failed
      attr_reader :trial, :failed

      def initialize(trial, shown, wanted)
        @trial = trial
        @shown = shown
        @wanted = wanted.failed
        @failed = JobList.new([])
      end

      def run = @shown.run

      def verdict
        # What the other jobs do changes nothing once each job that failed on
        # the branch has passed.
        @wanted.any? && @wanted.beyond(passes.names).none? ? :passes : :untold
      end

      def passes = @shown.passes

      def going? = run&.ended? == false

      def unpassed(retrial) = pending(retrial.steps)

      def pending(steps)
        run = self.run
        return steps.wait(run, @trial) if run && going?

        @trial.spent? ? canceled(steps.failure) : steps.start(self)
      end

      def surplus = going? && verdict == :passes ? [@trial] : []

      def spent? = @trial.spent?

      def short = @trial.branch.short

      def lacking = @failed

      def again(_jobs) = TryAgain.new(@trial)

      private

      def canceled(failure)
        Report.new(failure, "GitHub canceled #{RerunLimit::ATTEMPTS} runs or more #{@trial.branch.place}, so the " \
                            "build cop can't tell whether that commit fails #{@wanted}, and reverts nothing.")
      end
    end
  end
end
