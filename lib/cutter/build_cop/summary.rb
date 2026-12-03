# frozen_string_literal: true

require_relative "verbatim"

module Cutter
  module BuildCop
    class Summary
      def initialize(hands, decisions, problems)
        @hands = hands
        @decisions = decisions
        @problems = problems
      end

      def to_s
        lines = @decisions.map(&:summary) + @problems.map { Verbatim.new(it.to_s).to_s }
        [@hands.summary, "", *lines.map { "- #{it}" }].join("\n")
      end
    end
  end
end
