# frozen_string_literal: true

require_relative "batch"
require_relative "waiting"

module Cutter
  module BuildCop
    class Pushed
      def initialize(failure, parent, per_push)
        @failure = failure
        @parent = parent
        @per_push = per_push
      end

      def decision
        parent = @failure.settle(@parent)
        return Batch.new(@failure, @failure.since(parent.commit), parent).decision if parent.passed?
        # The parent's run, red too, is judged first: its commit may be the
        # one that broke the branch.
        return @failure.before(parent).decision if parent.failed?

        parent.ended? ? unjudged(parent) : waiting(parent)
      end

      private

      def unjudged(parent)
        # A run GitHub canceled never runs again, so waiting for it would wait
        # forever: it is no parent's run.
        @per_push.alone(@failure, "#{parent}, of its parent, #{parent.commit[0, 7]}, ended without passing or failing")
      end

      def waiting(parent)
        Waiting.new(@failure.branch, "#{@failure.run} failed, and #{parent}, of its parent, #{parent.commit[0, 7]}, " \
                                     "hasn't passed or failed, so the build cop waits for it.")
      end
    end
  end
end
