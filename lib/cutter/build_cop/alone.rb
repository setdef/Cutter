# frozen_string_literal: true

require_relative "bisected"
require_relative "culprit"
require_relative "pair"
require_relative "repeat"
require_relative "try_before"
require_relative "waiting"

module Cutter
  module BuildCop
    class Alone
      # @dynamic failure
      attr_reader :failure

      def initialize(failure, blame, trial)
        @failure = failure
        @blame = blame
        @trial = trial
      end

      def commit = @blame.commit

      def failing = @failure.red_jobs.failed

      def trials = [@trial].select(&:left?)

      def broke(jobs, run) = culprit(@blame.with(", while #{before} passes #{jobs} in #{run}"))

      def again(jobs, run)
        Repeat.new(@failure, [@failure.run], "It failed again, but #{before} then passed #{jobs} in #{run}")
      end

      def outside(tried)
        "It failed again, and #{@blame}, but #{before} fails #{tried.failed} too in #{tried.run}, so the failure " \
          "isn't #{commit.short}'s, and the build cop reverts nothing."
      end

      def steps = self

      def unrun(_tried) = Bisected.new(untried, trials)

      def wait(run, trial)
        Waiting.new(@failure.branch, "#{@failure.run} failed again, and #{@blame}. To tell whether the failure began " \
                                     "outside the repository, the build cop waits for #{run}, #{trial.branch.place}.")
      end

      def start(trial)
        TryBefore.new(Pair.new(@failure, trial, "It failed again, and #{@blame}"), -> { untried })
      end

      def untried
        short = @trial.branch.short
        culprit(@blame.with(", though the commit before it, #{short}, wasn't tried again",
                            "The commit before it, #{short}, wasn't tried again, so the failure may have begun " \
                            "outside the repository.\n\n"))
      end

      private

      def before = "the commit before it, #{@trial.branch.short},"

      def culprit(blame) = Culprit.new(@failure, blame).decision
    end
  end
end
