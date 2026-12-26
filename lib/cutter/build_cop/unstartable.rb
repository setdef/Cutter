# frozen_string_literal: true

require_relative "bisected"
require_relative "found"

module Cutter
  module BuildCop
    class Unstartable
      def initialize(failure, suspects, judge)
        @failure = failure
        @suspects = suspects
        @judge = judge
      end

      def decision(span)
        found = Found.new(@failure, @suspects, @suspects.fetch(span.failed))
        # Each suspect's parent passed in a trial of this bisection but the
        # first's, which last passed on the branch, perhaps long ago.
        # GitHub refuses to start a workflow at a commit that leaves it unable
        # to start (cli/cli#12610), so no trial repeats the last one's failure.
        span.tried? ? cleaned(found.blamed) : by_parent(found)
      end

      private

      def by_parent(found)
        @judge.step(found.parent, fails: -> { cleaned(found.parent_fails) }, passes: -> { cleaned(found.blamed) })
      end

      def cleaned(decision) = Bisected.new(decision, @judge.branches)
    end
  end
end
