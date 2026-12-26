# frozen_string_literal: true

module Cutter
  module BuildCop
    class TryBefore
      def initialize(pair, untried)
        @pair = pair
        @step = pair
        @untried = untried
      end

      def action = @step.action

      def commit = @step.commit

      def run = @step.run

      def branch = @step.branch

      def summary = @step.summary

      def acts? = @step.acts?

      def stops? = @step.stops?

      def pending? = @step.pending?

      def beside(_step) = self

      def take(hands)
        @pair.both(hands) { return give_up.take(hands) }
      end

      private

      def give_up = @step = @untried.call
    end
  end
end
