# frozen_string_literal: true

require_relative "found"
require_relative "repeat"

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

      def steps = @judge.steps(@tried.run)

      def broke(_jobs, _run) = blamed

      def again(jobs, run)
        # Once a failure that kept the branch red has ended, the branch's own
        # run shows it at once, and the search goes on only when it fails.
        Repeat.new(failure, [@tried.run, failure.run].compact,
                   "#{sentence}, but its parent then passed #{jobs} in #{run}")
      end

      def outside(before)
        "#{sentence}, in #{@tried.run}, but its parent, #{before.short}, fails #{before.failed} too in " \
          "#{before.run}, so the failure isn't #{commit.short}'s: it began before it, or outside the repository, and " \
          "the build cop reverts nothing."
      end

      def unrun(before) = before.pending(steps)
    end
  end
end
