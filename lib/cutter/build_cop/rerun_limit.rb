# frozen_string_literal: true

module Cutter
  module BuildCop
    class RerunLimit
      # The attempts a run gets while none of them shows a job that failed.
      ATTEMPTS = 3
      # How many reruns in a row GitHub cancels before a run gets no more.
      CANCELED = ATTEMPTS - 1

      def self.spent?(run) = run.attempts - run.attempt.number >= CANCELED

      def self.unspent(runs) = runs.compact.reject { spent?(it) }

      def initialize(run, failed)
        @run = run
        @failed = failed
        @attempts = run.attempts
      end

      def left?
        # A job that failed gets its second failure however many attempts the ones
        # it needs took, unless GitHub keeps canceling them.
        @failed.any? ? !RerunLimit.spent?(@run) : @attempts < ATTEMPTS
      end

      def to_s
        "Its #{@attempts - 1} reruns didn't show whether its failed jobs fail again. The build cop stops running " \
          "them again once GitHub has canceled #{CANCELED} reruns in a row, or none of #{ATTEMPTS} attempts shows a " \
          "job that failed, so it reverts nothing."
      end
    end
  end
end
