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
        failures(problems).each { step.error(it) }.empty? ? 0 : 1
      end

      def summary(problems)
        lines = @decisions.map(&:summary) + shown(problems)
        [@hands.summary, "", *lines.map { "- #{it}" }].join("\n")
      end

      def shown(problems) = problems.map { Verbatim.new(it).to_s }

      def failures(problems) = problems + (@revert ? @decisions.select(&:stops?).map(&:summary) : [])
    end
  end
end
