# frozen_string_literal: true

require_relative "outcome"

module Cutter
  module BuildCop
    class Round
      def initialize(inputs, step, desk, halt)
        @inputs = inputs
        @step = step
        @desk = desk
        @halt = halt
      end

      def run(github, clones, app)
        turns = @inputs.branches(github).map { it.turn(github, clones) }
        status = taken(turns, @inputs.hands(github, app))
        return status unless @inputs.revert?

        # A project has more to hear of than its branches, and this run is one
        # that it has anyway.
        [status, yield(turns, @step, @desk)].max.to_i
      end

      private

      def taken(turns, hands)
        return @halt.quiet(@inputs.quiet) if turns.empty?

        Outcome.new(turns, hands, revert: @inputs.revert?).take(@step, @desk)
      end
    end
  end
end
