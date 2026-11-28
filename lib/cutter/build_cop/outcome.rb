# frozen_string_literal: true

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
        step.output(outputs)
        step.summarize(summary(problems))
        failures(problems).each { step.error(it) }.empty? ? 0 : 1
      end

      def outputs
        acted = @decisions.find { it.action != "none" }
        { action: acted&.action || "none", commit: acted&.commit.to_s, run: acted&.run.to_s }
      end

      def summary(problems) = [@hands.summary, "", *(@decisions.map(&:summary) + problems).map { "- #{it}" }].join("\n")

      def failures(problems) = problems + (@revert ? @decisions.select(&:stops?).map(&:summary) : [])
    end
  end
end
