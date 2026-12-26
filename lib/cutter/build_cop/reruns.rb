# frozen_string_literal: true

require_relative "report"
require_relative "rerun"
require_relative "runnerless"
require_relative "waiting"

module Cutter
  module BuildCop
    class Reruns
      # The attempts a run gets: its first, and two reruns of its failed jobs.
      ATTEMPTS = 3

      def self.spent?(run)
        # GitHub canceled each rerun since the attempt that judges the run.
        run.attempts - run.attempt.number >= ATTEMPTS - 1
      end

      def self.unspent(runs) = runs.compact.reject { spent?(it) }

      def initialize(failure)
        @failure = failure
        @run = failure.run
      end

      def decision
        return waiting if @run.waiting?

        jobs = @failure.red_jobs
        # A job that never got a runner has a limit of its own.
        jobs.runnerless? ? Runnerless.new(@failure).decision : counted(jobs)
      end

      private

      def counted(jobs)
        # Only an attempt after the first that failed judges a run by its
        # commits: a rerun that was canceled never ran the jobs again. A run
        # that never started has no jobs to run again, and GitHub refuses to
        # run them, so its commits judge it at once. A job that was canceled
        # says nothing of a commit, so neither does an attempt that shows no
        # job that failed.
        return if !jobs.started? || (@run.rerun? && jobs.failed.any?)

        @run.attempts < ATTEMPTS ? Rerun.new(@failure) : Report.new(@failure, exhausted)
      end

      def waiting
        Waiting.new(@failure.branch, "#{@run} failed, and its attempt #{@run.attempts} hasn't ended, so the build " \
                                     "cop waits for it.")
      end

      def exhausted
        "Its #{@run.attempts - 1} reruns didn't show whether its failed jobs fail again, and the build cop runs a " \
          "run's failed jobs again only until the run has #{ATTEMPTS} attempts, so it reverts nothing."
      end
    end
  end
end
