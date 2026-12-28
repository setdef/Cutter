# frozen_string_literal: true

require_relative "branch"
require_relative "followed"
require_relative "per_push_branch"
require_relative "trial_branches"

module Cutter
  module BuildCop
    class Workflows
      # @dynamic batched, per_push
      attr_reader :batched, :per_push

      def initialize(batched, per_push)
        @batched = batched
        @per_push = per_push
      end

      def all = [@batched, @per_push].compact

      def guards(github, since, guards)
        # Both workflows, and every branch, share one answer of GitHub's about
        # the `bisect/` branches.
        trials = TrialBranches.new(github)
        batched = Followed.new(Branch, @batched, github.runs(@batched, since), trials)
        pushed = Followed.new(PerPushBranch, @per_push.to_s, @per_push&.then { github.runs(it, since) } || {}, trials)
        guards.of(pushed, batched, github)
      end

      def started(github, since, guarded)
        all.flat_map { github.started(it, since) }.select { it.watched?(guarded) }
      end

      def to_s = all.join(" or ")
    end
  end
end
