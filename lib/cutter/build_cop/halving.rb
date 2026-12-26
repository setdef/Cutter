# frozen_string_literal: true

require_relative "bisect"
require_relative "waiting"

module Cutter
  module BuildCop
    class Halving
      # @dynamic failure
      attr_reader :failure

      def initialize(failure, commits, child: nil)
        @failure = failure
        @commits = commits
        @child = child
      end

      def wait(run, trial)
        Waiting.new(@failure.branch, "#{@failure.run} #{@failure.red_jobs.outcome}, and the build cop bisects the " \
                                     "#{@commits.size} commits it tested: it waits for #{run}, #{trial.branch.place}.")
      end

      def stop(run, trial)
        # Once stopped, the run would leave the watch nothing to wait for, and the
        # bisection would go on only at the schedule's pace.
        wait(run, trial)
      end

      def start(untried) = Bisect.new(@failure, @commits, untried.trial, @child)
    end
  end
end
