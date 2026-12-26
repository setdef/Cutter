# frozen_string_literal: true

require_relative "bisected"
require_relative "culprit"
require_relative "incomparable"
require_relative "reruns"
require_relative "sole_steps"

module Cutter
  module BuildCop
    class Alone
      # @dynamic steps
      attr_reader :steps

      def initialize(failure, blame, trial)
        @failure = failure
        @blame = blame
        @trial = trial
        @steps = SoleSteps.new(failure, blame, trial.branch.short)
      end

      def commit = @blame.commit

      def failing = @failure.red_jobs.failed

      def trials = [@trial].select(&:left?)

      def broke(jobs, run)
        Culprit.new(@failure.only(jobs), @blame.with(", while #{earlier} passes #{jobs} in #{run}")).decision
      end

      def spent? = Reruns.spent?(@failure.run)

      def again(apart) = @steps.trying(apart.again, "#{passed(apart)} at another time")

      def incomparable(apart) = Incomparable.new(@failure, passed(apart), commit:)

      def outside(tried)
        "It failed again, and #{@blame}, but #{earlier} fails #{tried.failed} too in #{tried.run}, so the failure " \
          "isn't #{commit.short}'s, and the build cop reverts nothing."
      end

      def unrun(_tried) = Bisected.new(@steps.untried, trials)

      private

      def passed(apart) = "It failed again, but the commit before it, #{apart}"

      def earlier = "the commit before it, #{@trial.branch.short},"
    end
  end
end
