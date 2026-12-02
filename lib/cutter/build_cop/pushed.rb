# frozen_string_literal: true

require_relative "batch"
require_relative "clear"

module Cutter
  module BuildCop
    class Pushed
      def initialize(failure, parent)
        @failure = failure
        @parent = parent
      end

      def decision
        parent = @failure.settle(@parent)
        return Batch.new(@failure, @failure.since(parent.commit), parent).decision if parent.passed?
        # The parent's run, red too, is judged first: its commit may be the
        # one that broke the branch.
        return @failure.before(parent).decision if parent.failed?

        waiting(parent)
      end

      private

      def waiting(parent)
        Clear.new(@failure.branch, "#{@failure.run} failed, and #{parent}, of its parent, #{parent.commit[0, 7]}, " \
                                   "hasn't passed or failed, so the build cop waits for it.")
      end
    end
  end
end
