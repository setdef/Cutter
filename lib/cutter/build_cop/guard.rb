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
        # A step for the per-push workflow's red run comes first, and the CI
        # workflow's red run waits for it: both could revert one commit.
        return [first] if first && first.action != "none"

        [first, @batched&.decision(github, clones)].compact
      end
    end
  end
end
