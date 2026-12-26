# frozen_string_literal: true

require_relative "abreast"
require_relative "found"
require_relative "repeat"
require_relative "rerun_limit"
require_relative "unsettled"

module Cutter
  module BuildCop
    class Narrowed < Found
      def initialize(failure, suspects, commit, judge)
        super(failure, suspects, commit)
        @judge = judge
        @tried = judge.tried(commit.sha)
      end

      def failing = @tried.failed

      def failings = failings_in(tried || failure.run)

      def trials = @judge.branches

      def steps = @judge.halving(child: unspent.first)

      def broke(jobs, _clearing) = only(jobs).blamed

      def spent? = unspent.empty?

      def again(apart) = Abreast.new(failure, runs, overruled(apart), apart.again)

      def repeat(apart) = Repeat.new(failure, runs, overruled(apart))

      def unsettled(apart) = Unsettled.new(failure, overruled(apart), commit:)

      def outside(before) = blameless(tried, before)

      def unrun(before) = before.pending(steps)

      private

      def tried = @tried.run

      def unspent(*others) = RerunLimit.unspent([tried, *others])

      def runs
        # Once a failure that kept the branch red has ended, the branch's own
        # run shows it at once, and the search goes on only when it fails.
        unspent(failure.run)
      end
    end
  end
end
