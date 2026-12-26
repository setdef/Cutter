# frozen_string_literal: true

require_relative "companions"
require_relative "judge"
require_relative "last_suspect"
require_relative "span"
require_relative "unstartable"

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
        @judge.tidied(search(Span.new(-1, @suspects.size - 1)))
      end

      private

      def search(span)
        return last.new(@failure, @suspects, @judge).decision(span) if span.narrow?

        @judge.step(@suspects.fetch(span.middle).sha, companions(span),
                    fails: -> { search(span.earlier) }, passes: -> { search(span.later) })
      end

      def started? = @failure.red_jobs.started?

      def companions(span)
        # A run that never started has no jobs to run beside another commit's.
        started? ? Companions.new(@judge, @suspects).halving(span) : @judge.halving
      end

      def last = started? ? LastSuspect : Unstartable
    end
  end
end
