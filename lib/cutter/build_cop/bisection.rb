# frozen_string_literal: true

require_relative "judge"
require_relative "last_suspect"
require_relative "span"

module Cutter
  module BuildCop
    class Bisection
      def initialize(failure, suspects, trials)
        @failure = failure
        @suspects = suspects
        @judge = Judge.new(failure, suspects, trials)
      end

      def decision
        # The run before this one passed on the first suspect's parent, and
        # this run failed on the last suspect.
        search(Span.new(-1, @suspects.size - 1))
      end

      private

      def search(span)
        return LastSuspect.new(@failure, @suspects, @judge).decision(span) if span.narrow?

        @judge.step(@suspects.fetch(span.middle).sha,
                    fails: -> { search(span.earlier) }, passes: -> { search(span.later) })
      end
    end
  end
end
