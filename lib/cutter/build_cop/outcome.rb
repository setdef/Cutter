# frozen_string_literal: true

require_relative "left"
require_relative "outputs"
require_relative "summary"
require_relative "taken"

module Cutter
  module BuildCop
    class Outcome
      def initialize(decisions, hands, revert:)
        @decisions = decisions
        @hands = hands
        @revert = revert
      end

      def take(step, desk)
        taken = @decisions.map { Taken.new(it, it.take(@hands)) }
        Left.new(taken).settle(desk, write(step, taken.flat_map(&:problems)))
      end

      private

      def write(step, problems)
        step.output(Outputs.new(@decisions).to_h)
        step.summarize(Summary.new(@hands, @decisions, problems).to_s)
        # Each problem says whether it fails the run: one that a later run of
        # the build cop decides again only warns.
        [*problems.map { it.announce(step) }, stopped(step)].max.to_i
      end

      def stopped(step)
        stops = @decisions.select { @revert && it.stops? }
        stops.each { step.error(it.summary) }.empty? ? 0 : 1
      end
    end
  end
end
