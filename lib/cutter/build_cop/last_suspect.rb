# frozen_string_literal: true

require_relative "found"

module Cutter
  module BuildCop
    class LastSuspect
      def initialize(failure, suspects, judge)
        @failure = failure
        @suspects = suspects
        @judge = judge
      end

      def decision(span)
        found = Found.new(@failure, @suspects, @suspects.fetch(span.failed))
        # Each suspect's parent passed in a trial of this bisection but the
        # first's, which last passed on the branch, perhaps long ago.
        return by_parent(found) unless span.tried?

        span.last_of?(@suspects) && repeatable? ? by_trial(found) : found.blamed(branches)
      end

      private

      def by_parent(found)
        @judge.step(found.parent, fails: -> { found.parent_fails(branches) }, passes: -> { found.blamed(branches) })
      end

      def by_trial(found)
        # Only the branch has shown the newest suspect to fail, so its trial
        # tells its failure from one that no commit made or no trial can repeat.
        @judge.step(@suspects.fetch(-1).sha,
                    fails: -> { found.blamed(branches) }, passes: -> { found.unrepeated(branches) })
      end

      def repeatable?
        # GitHub refuses to start a workflow at a commit that leaves it unable
        # to start (cli/cli#12610), so no trial can repeat such a failure.
        @failure.red_jobs.started?
      end

      def branches = @judge.branches
    end
  end
end
