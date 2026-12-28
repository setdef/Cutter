# frozen_string_literal: true

require_relative "left"
require_relative "outputs"
require_relative "summary"

module Cutter
  module BuildCop
    class Outcome
      def initialize(turns, hands, revert:)
        @turns = turns
        @hands = hands
        @revert = revert
      end

      def take(step, desk)
        taken = @turns.flat_map { it.taken(@hands) }
        Left.new(taken).settle(desk, write(step, taken.map(&:decision), taken.flat_map(&:problems)))
      end

      private

      def write(step, decisions, problems)
        step.output(Outputs.new(decisions).to_h)
        step.summarize(Summary.new(@hands, decisions, problems).to_s)
        # Each problem says whether it fails the run: one that a later run of
        # the build cop decides again only warns.
        [*problems.map { it.announce(step) }, stopped(step, decisions)].max.to_i
      end

      def stopped(step, decisions)
        stops = decisions.select { @revert && it.stops? }
        stops.each { step.error(it.summary) }.empty? ? 0 : 1
      end
    end
  end
end
