# frozen_string_literal: true

module Cutter
  module BuildCop
    class Bisected
      def initialize(decision, trials)
        @decision = decision
        @trials = trials
      end

      def action = @decision.action

      def commit = @decision.commit

      def run = @decision.run

      def branch = @decision.branch

      def summary = @decision.summary

      def acts? = @trials.any? || @decision.acts?

      def stops? = @decision.stops?

      def pending? = @decision.pending?

      def beside(step) = self.class.new(@decision.beside(step), @trials)

      def take(hands)
        problem = @decision.take(hands)
        # The trials' runs outlast their branches, so a run of the build cop
        # after a revert that didn't land finds the same culprit.
        unfinished = hands.finish(ended)
        problem || unfinished
      end

      private

      # @dynamic decision
      attr_reader :decision

      def ended
        # Another branch with a commit in common may wait for the same try.
        @trials.reject { it.branch.claimed?(branch) }
      end
    end
  end
end
