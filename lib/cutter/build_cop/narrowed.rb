# frozen_string_literal: true

require_relative "abreast"
require_relative "found"
require_relative "incomparable"
require_relative "reruns"

module Cutter
  module BuildCop
    class Narrowed < Found
      def initialize(failure, suspects, commit, judge)
        super(failure, suspects, commit)
        @judge = judge
        @tried = judge.tried(commit.sha)
      end

      def failing = @tried.failed

      def trials = @judge.branches

      def steps = @judge.halving(child: (tried unless spent?))

      def broke(jobs, _run) = only(jobs).blamed

      def spent? = [tried].compact.any? { Reruns.spent?(it) }

      def again(apart)
        # Once a failure that kept the branch red has ended, the branch's own
        # run shows it at once, and the search goes on only when it fails.
        Abreast.new(failure, [tried, failure.run].compact.reject { Reruns.spent?(it) },
                    "#{passed(apart)} at another time", apart.again)
      end

      def incomparable(apart) = Incomparable.new(failure, passed(apart), commit:)

      def outside(before)
        "#{sentence}, in #{@tried.run}, but its parent, #{before.short}, fails #{before.failed} too in " \
          "#{before.run}, so the failure isn't #{commit.short}'s: it began before it, or outside the repository, and " \
          "the build cop reverts nothing."
      end

      def unrun(before) = before.pending(steps)

      private

      def tried = @tried.run

      def passed(apart) = "#{sentence}, but its parent, #{apart}"
    end
  end
end
