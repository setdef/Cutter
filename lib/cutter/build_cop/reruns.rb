# frozen_string_literal: true

require_relative "report"
require_relative "rerun"
require_relative "rerun_limit"
require_relative "runnerless"
require_relative "waiting"

module Cutter
  module BuildCop
    class Reruns
      def initialize(failure)
        @failure = failure
        @run = failure.run
      end

      def decision
        return waiting if @run.waiting?

        jobs = @failure.red_jobs
        # A job that never got a runner has a limit of its own.
        Runnerless.all?(jobs) ? Runnerless.new(@failure).decision : counted(jobs)
      end

      def twice = @twice ||= @failure.history.twice(failed)

      def due? = limit.left? && failed.beyond(twice.names).any?

      private

      def failed = @failure.red_jobs.failed

      def limit = RerunLimit.new(@run, failed)

      def counted(jobs)
        # Only a job that failed twice judges a run by its commits: a rerun that
        # was canceled never ran the jobs again. A run that never started has no
        # jobs to run again, and GitHub refuses to run them, so its commits judge
        # it at once. A job that was canceled says nothing of a commit, so neither
        # does an attempt that shows no job that failed.
        return if !jobs.started? || twice.any?

        limit.left? ? Rerun.new(@failure) : Report.new(@failure, limit.to_s)
      end

      def waiting
        Waiting.new(@failure.branch, "#{@run} failed, and its attempt #{@run.attempts} hasn't ended, so the build " \
                                     "cop waits for it.")
      end
    end
  end
end
