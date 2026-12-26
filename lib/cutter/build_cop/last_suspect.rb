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
        suspect = @suspects.fetch(span.failed)
        blaming = -> { retried(suspect, span.before(@suspects)) }
        span.tried? && span.last_of?(@suspects) ? tried_last(suspect, blaming) : blaming.call
      end

      private

      def tried_last(suspect, blaming)
        # Only the branch has shown the newest suspect to fail, so its trial
        # tells its failure from one that no commit made or no trial can repeat.
        @judge.step(suspect.sha, fails: blaming, passes: -> { unrepeated(suspect) })
      end

      def retried(suspect, before)
        found = Narrowed.new(@failure, @suspects, suspect, @judge)
        Retrial.new(@failure, found, @judge.tried(before)).decision
      end

      def unrepeated(suspect)
        Unrepeated.new(@failure, Found.new(@failure, @suspects, suspect), @judge).decision
      end
    end
  end
end
