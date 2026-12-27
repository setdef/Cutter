# frozen_string_literal: true

require_relative "instead"
require_relative "taken"

module Cutter
  module BuildCop
    class Turn
      # @dynamic decisions
      attr_reader :decisions

      def self.beside(first, second) = new([first&.beside(second), second].compact)

      def initialize(decisions, &rest)
        @decisions = decisions
        @rest = rest
      end

      def busy? = @decisions.any? { it.acts? || it.pending? || it.stops? }

      def taken(hands) = @decisions.flat_map { take(it, hands) }

      private

      def take(decision, hands)
        result = decision.take(hands)
        case result
        when Instead then other(result.decision).taken(hands)
        else [Taken.new(decision, result)]
        end
      end

      def other(decision)
        # The step that was refused did nothing, so a report in its place
        # leaves the branch to the step that would have waited for it.
        decision.acts? ? Turn.new([decision]) : Turn.beside(decision, @rest&.call)
      end
    end
  end
end
