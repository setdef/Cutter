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

      def passes? = !@started || (ended? && @jobs.unrun.none?)

      def missing?
        # No rerun runs a job that GitHub skips for its `if:`, or that the
        # workflow lacks at this commit.
        ended? && @jobs.unrun.any?
      end

      def blocked?
        # GitHub doesn't say why it skipped a job. In a run that failed, a job
        # that this one needs may have.
        missing? && (red.names.any? || !red.started?)
      end

      private

      def red = @jobs.red

      def ended? = @jobs.final? && [@jobs.stranded, @jobs.canceled].none?(&:any?)
    end
  end
end
