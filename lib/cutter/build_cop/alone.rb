# frozen_string_literal: true

require_relative "bisected"
require_relative "culprit"
require_relative "repeat"
require_relative "rerun_limit"
require_relative "sole_steps"
require_relative "unsettled"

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

      def failings = @failure.history.failings(@failure.run)

      def trials = [@trial].select(&:left?)

      def broke(jobs, clearing)
        Culprit.new(@failure.judged { it.only(jobs) }, @blame.with(", while #{earlier} #{clearing}")).decision
      end

      def spent? = RerunLimit.spent?(@failure.run)

      def again(apart) = @steps.trying(apart.again, passed(apart))

      def repeat(apart) = Repeat.new(@failure, [@failure.run], passed(apart))

      def unsettled(apart) = Unsettled.new(@failure, passed(apart), commit:)

      def outside(tried)
        "It failed again, and #{@blame}, but #{earlier} #{tried.fault}, so the failure isn't #{commit.short}'s, and " \
          "the build cop reverts nothing."
      end

      def unrun(_tried) = Bisected.new(@steps.untried, trials)

      private

      def passed(apart) = "It failed again, but the commit before it, #{apart}"

      def earlier = "the commit before it, #{@trial.branch.short},"
    end
  end
end
