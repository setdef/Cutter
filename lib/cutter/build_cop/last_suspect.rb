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
        retrial = retrial(span)
        # The branch's run has shown the newest suspect to fail, so one failure
        # of its trial since the commit before passed is enough.
        retrial.blames? || !span.last_of?(@suspects) ? retrial.decision : tried_last(suspect(span), retrial)
      end

      private

      def suspect(span) = @suspects.fetch(span.failed)

      def tried_last(last, retrial)
        # Only the branch has shown the newest suspect to fail, so its trial
        # tells its failure from one that no commit made or no trial can repeat.
        @judge.step(last.sha, fails: -> { retrial.decision }, passes: -> { unrepeated(last) })
      end

      def retrial(span)
        found = Narrowed.new(@failure, @suspects, suspect(span), @judge)
        Retrial.new(@failure, found, @judge.tried(span.before(@suspects)))
      end

      def unrepeated(suspect)
        Unrepeated.new(@failure, Found.new(@failure, @suspects, suspect), @judge).decision
      end
    end
  end
end
