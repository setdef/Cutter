# frozen_string_literal: true

require_relative "abreast"
require_relative "bisect"
require_relative "waiting"

module Cutter
  module BuildCop
    class Halving
      # @dynamic failure
      attr_reader :failure

      def initialize(failure, commits, child: nil, before: nil)
        @failure = failure
        @commits = commits
        @child = child
        @before = before
      end

      def wait(run, trial)
        Waiting.new(@failure.branch, "#{@failure.run} #{@failure.red_jobs.outcome}, and the build cop bisects the " \
                                     "#{@commits.size} commits it tested: it waits for #{run}, #{trial.branch.place}.")
      end

      def start(untried) = Bisect.new(@failure, @commits, untried.trial, @child)

      def beside(rerun, failure)
        # A commit that is to blame if it fails again gets its rerun beside a
        # try of its parent.
        again = @before&.again(@failure.red_jobs.failed)
        again ? Abreast.new(failure, [failure.run], "A failed job could be flaky", again) : rerun
      end
    end
  end
end
