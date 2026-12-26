# frozen_string_literal: true

require_relative "failed_jobs"
require_relative "jobs_apart"
require_relative "judgment"
require_relative "waiting"

module Cutter
  module BuildCop
    class Pushed
      def initialize(failure, parent, per_push)
        @failure = failure
        @parent = failure.settle(parent)
        @per_push = per_push
      end

      def decision
        return failed_jobs.decision if @parent.passed?
        return red_parent if @parent.failed?

        @parent.ended? ? unjudged : waiting
      end

      private

      def red_parent
        # The parent's run is judged first: its commit may be the one that broke
        # the branch. When it isn't, this commit may have broken a job that passed
        # there.
        passes = @failure.history.last_passes([@parent], @failure.red_jobs.failed)
        JobsApart.new(@failure, passes).instead_of(Judgment.new(@failure.before(@parent)).decision)
      end

      def failed_jobs = FailedJobs.new(@failure, @parent)

      def shown = "#{@parent}, of its parent, #{@parent.commit[0, 7]},"

      def unjudged
        # A run GitHub canceled never runs again, so waiting for it would wait
        # forever: it is no parent's run.
        @per_push.alone(@failure, "#{shown} ended without passing or failing")
      end

      def waiting
        Waiting.new(@failure.branch, "#{@failure.run} failed, and #{shown} hasn't passed or failed, so the build cop " \
                                     "waits for it.")
      end
    end
  end
end
