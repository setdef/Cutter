# frozen_string_literal: true

require_relative "own_commit"
require_relative "rerun"
require_relative "reruns"

module Cutter
  module BuildCop
    class Judgment
      def self.of_newest(failure, github) = new(failure, OwnCommit.new(failure, github))

      def initialize(failure, own = nil)
        @failure = failure
        # Cutter's commit for a release, which goes first.
        @own = own
      end

      def decision
        # A flaky job passes when it runs again, so nothing else runs until a job
        # has failed twice.
        reruns = Reruns.new(@failure)
        reruns.decision || @own&.decision || judged(reruns)
      end

      private

      def judged(reruns)
        step = @failure.guarded.judge(repeated(reruns))
        # A job that failed for the first time in the newest attempt may still show
        # a commit that broke it.
        step.stops? && reruns.due? ? Rerun.new(@failure) : step
      end

      def repeated(reruns)
        # A run that never started has no job that failed.
        @failure.judged { it.started? ? it.only(reruns.twice) : it }
      end
    end
  end
end
