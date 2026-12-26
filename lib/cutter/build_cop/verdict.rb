# frozen_string_literal: true

module Cutter
  module BuildCop
    class Verdict
      def initialize(jobs, wanted)
        @jobs = jobs
        @started = wanted.started?
      end

      def fails?
        # A job that failed on the branch and twice in the trial says the commit
        # fails as the branch did. A run that never started failed no job, so a
        # trial repeats it only by not starting either.
        @started ? @jobs.twice.any? : !red.started?
      end

      def passes? = !@started || @jobs.unpassed.none?

      def missing?
        # No rerun runs a job that GitHub skips for its `if:`, or that the
        # workflow lacks at this commit.
        ended? && @jobs.unrun.any?
      end

      def blocked?
        # GitHub doesn't say why it skipped a job. In a run that failed, a job
        # that this one needs may have.
        cut_short? || (missing? && (red.names.any? || !red.started?))
      end

      private

      def cut_short?
        # GitHub cancels the rest of a matrix once one of its jobs fails. In the
        # first attempts, the job may still come to its end before the other.
        red.failed.any? && @jobs.canceled.any? && @jobs.over?
      end

      def red = @jobs.red

      def ended? = @jobs.final? && [@jobs.stranded, @jobs.canceled].none?(&:any?)
    end
  end
end
