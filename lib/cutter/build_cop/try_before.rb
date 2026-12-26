# frozen_string_literal: true

require_relative "instead"

module Cutter
  module BuildCop
    class TryBefore
      def initialize(pair, untried)
        @pair = pair
        @untried = untried
        @other = nil
      end

      def action = step.action

      def commit = step.commit

      def run = step.run

      def branch = step.branch

      def summary = step.summary

      def acts? = step.acts?

      def stops? = step.stops?

      def pending? = step.pending?

      def beside(_step) = self

      def take(hands)
        told = @pair.start(hands) { @other = @untried.call }
        problem = finish(hands)
        # What a person has to hear of the refusal outlives the other step, but
        # not a step still to take in its place.
        problem.is_a?(Instead) ? problem : told || problem
      end

      private

      def finish(hands)
        other = @other
        other ? other.take(hands) : @pair.rerun(hands)
      end

      def step = @other || @pair
    end
  end
end
