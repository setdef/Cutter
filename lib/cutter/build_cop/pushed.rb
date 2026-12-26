# frozen_string_literal: true

require_relative "batch"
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
        return batch.decision if @parent.passed?
        # The parent's run, red too, is judged first: its commit may be the
        # one that broke the branch.
        return Judgment.new(@failure.before(@parent)).decision if @parent.failed?

        @parent.ended? ? unjudged : waiting
      end

      def beside(rerun) = @parent.passed? ? batch.beside(rerun) : rerun

      private

      def batch = Batch.since(@parent, @failure)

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
