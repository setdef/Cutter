# frozen_string_literal: true

module Cutter
  module BuildCop
    class Guard
      def initialize(per_push, batched)
        @per_push = per_push
        @batched = batched
      end

      def decisions(github, clones)
        first = @per_push&.decision(github, clones)
        # A step that acts on GitHub comes first, and the CI workflow's red run
        # waits for it: both could revert one commit.
        return [first] if first&.acts?

        second = @batched&.decision(github, clones)
        [first&.beside(second), second].compact
      end
    end
  end
end
