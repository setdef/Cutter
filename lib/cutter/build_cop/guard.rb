# frozen_string_literal: true

require_relative "turn"

module Cutter
  module BuildCop
    class Guard
      def initialize(per_push, batched)
        @per_push = per_push
        @batched = batched
      end

      def turn(github, clones)
        first = @per_push&.decision(github, clones)
        rest = -> { @batched&.decision(github, clones) }
        # A step that acts on GitHub comes first, and the CI workflow's red run
        # waits for it: both could revert one commit.
        first&.acts? ? Turn.new([first], &rest) : Turn.beside(first, rest.call)
      end
    end
  end
end
