# frozen_string_literal: true

module Cutter
  module BuildCop
    class Bisected
      def initialize(decision, branches)
        @decision = decision
        @branches = branches
      end

      def action = @decision.action

      def commit = @decision.commit

      def run = @decision.run

      def branch = @decision.branch

      def summary = @decision.summary

      def acts? = !@branches.empty? || @decision.acts?

      def stops? = @decision.stops?

      def pending? = @decision.pending?

      def beside(step) = Bisected.new(@decision.beside(step), @branches)

      def take(hands)
        problem = @decision.take(hands)
        # The trials' runs outlast their branches, so a run of the build cop
        # after a revert that didn't land finds the same culprit.
        hands.delete(@branches)
        problem
      end
    end
  end
end
