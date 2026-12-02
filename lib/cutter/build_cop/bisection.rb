# frozen_string_literal: true

require_relative "bisect"
require_relative "found"
require_relative "span"

module Cutter
  module BuildCop
    class Bisection
      def initialize(failure, suspects)
        @failure = failure
        @suspects = suspects
      end

      def decision
        # The run before this one passed on the first suspect's parent, and
        # this run failed on the last suspect.
        search(Span.new(-1, @suspects.size - 1))
      end

      private

      def search(span)
        return found(span) if span.narrow?

        trial = trial(@suspects.fetch(span.middle).sha)
        case @failure.failing(trial)
        when true then search(span.earlier)
        when false then search(span.later)
        else pending(trial)
        end
      end

      def found(span)
        found = Found.new(@failure, @suspects, @suspects.fetch(span.failed))
        # Each suspect's parent passed in a trial of this bisection but the
        # first's, which last passed on the branch, perhaps long ago.
        span.tried? ? found.blamed : by_parent(found)
      end

      def by_parent(found)
        parent = trial(found.parent)
        case @failure.failing(parent)
        when true then found.parent_fails(parent)
        when false then found.blamed
        else pending(parent)
        end
      end

      def pending(trial) = Bisect.next(@failure, @suspects, trial)

      def trial(commit) = @failure.trials.of(commit)
    end
  end
end
