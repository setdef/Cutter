# frozen_string_literal: true

require_relative "outputs"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Outcome
      def initialize(decisions, hands, revert:)
        @decisions = decisions
        @hands = hands
        @revert = revert
      end

      def take(step) = write(step, @decisions.filter_map { it.take(@hands) })

      private

      def write(step, problems)
        step.output(Outputs.new(@decisions).to_h)
        step.summarize(summary(problems))
        # Each problem says whether it fails the run: one that a later run of
        # the build cop decides again only warns.
        [*problems.map { it.announce(step) }, stopped(step)].max.to_i
      end

      def summary(problems)
        lines = @decisions.map(&:summary) + problems.map { Verbatim.new(it.to_s).to_s }
        [@hands.summary, "", *lines.map { "- #{it}" }].join("\n")
      end

      def stopped(step)
        stops = @decisions.select { @revert && it.stops? }
        stops.each { step.error(it.summary) }.empty? ? 0 : 1
      end
    end
  end
end
