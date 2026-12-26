# frozen_string_literal: true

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
        search(Span.new(-1, @suspects.size - 1))
      end

      private

      def search(span)
        return last.new(@failure, @suspects, @judge).decision(span) if span.narrow?

        @judge.step(@suspects.fetch(span.middle).sha, child(span),
                    fails: -> { search(span.earlier) }, passes: -> { search(span.later) })
      end

      def started? = @failure.red_jobs.started?

      def last = started? ? LastSuspect : Unstartable

      def child(span)
        # When the middle passes, the commit after it is to blame, if it fails
        # while the middle runs or after, so the build cop runs both at once.
        return unless span.last_step? && started?

        @judge.tried(@suspects.fetch(span.failed).sha).run
      end
    end
  end
end
