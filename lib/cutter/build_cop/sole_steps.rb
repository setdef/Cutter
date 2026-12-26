# frozen_string_literal: true

require_relative "culprit"
require_relative "pair"
require_relative "tidied"
require_relative "try_before"
require_relative "waiting"

module Cutter
  module BuildCop
    class SoleSteps
      # @dynamic failure
      attr_reader :failure

      def initialize(failure, blame, before)
        @failure = failure
        @blame = blame
        @before = before
      end

      def wait(run, trial)
        Waiting.new(@failure.branch, "#{@failure.run} failed again, and #{@blame}. To tell whether the failure began " \
                                     "outside the repository, the build cop waits for #{run}, #{trial.branch.place}.")
      end

      def stop(run, trial)
        # What the other jobs of the run do shows nothing more.
        Tidied.of(wait(run, trial), [trial])
      end

      def start(untried)
        trying(untried.again(@failure.red_jobs.failed), "It failed again, and #{@blame}")
      end

      def trying(again, why) = TryBefore.new(Pair.new(@failure, again, why), -> { untried })

      def untried
        blame = @blame.with(", though the commit before it, #{@before}, wasn't tried again",
                            "The commit before it, #{@before}, wasn't tried again, so the failure may have begun " \
                            "outside the repository.\n\n")
        Culprit.new(@failure, blame).decision
      end
    end
  end
end
