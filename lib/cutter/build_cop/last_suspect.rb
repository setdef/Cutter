# frozen_string_literal: true

require_relative "narrowed"
require_relative "retrial"
require_relative "unrepeated"

module Cutter
  module BuildCop
    class LastSuspect
      def initialize(failure, suspects, judge)
        @failure = failure
        @suspects = suspects
        @judge = judge
      end

      def decision(span)
        blaming = -> { retried(span) }
        span.tried? && span.last_of?(@suspects) ? tried_last(span, blaming) : blaming.call
      end

      private

      def suspect(span) = @suspects.fetch(span.failed)

      def tried_last(span, blaming)
        # Only the branch has shown the newest suspect to fail, so its trial
        # tells its failure from one that no commit made or no trial can repeat.
        last = suspect(span)
        @judge.step(last.sha, @judge.halving(before: @judge.idle(span.before(@suspects))),
                    fails: blaming, passes: -> { unrepeated(last) })
      end

      def retried(span)
        found = Narrowed.new(@failure, @suspects, suspect(span), @judge)
        Retrial.new(@failure, found, @judge.tried(span.before(@suspects))).decision
      end

      def unrepeated(suspect)
        Unrepeated.new(@failure, Found.new(@failure, @suspects, suspect), @judge).decision
      end
    end
  end
end
