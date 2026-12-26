# frozen_string_literal: true

require_relative "red_jobs"

module Cutter
  module BuildCop
    class TrialJobs
      def initialize(run, github, wanted)
        @run = run
        @jobs = run.jobs(github)
        @wanted = wanted.failed
        # A run that passed has no red job, which RedJobs.of would read as a
        # run that never started.
        @red = run.passed? ? RedJobs.new([]) : RedJobs.of(@jobs.red)
      end

      def started? = @red.started?

      def final?
        # A rerun of the failed jobs that is still due may run a job that GitHub
        # skipped for them.
        @run.passed? || @run.rerun? || !started?
      end

      def failed = @red.failed.among(@wanted)

      def failed? = failed.any?

      def passed = @jobs.passed

      def missing?
        # No rerun runs a job that GitHub skips for its `if:`, or that the
        # workflow lacks at this commit.
        final? && unrun.any? && [stranded, canceled].none?(&:any?)
      end

      def stranded = @red.stranded.among(@wanted)

      def canceled = @red.canceled.among(@wanted)

      def unrun = @wanted.beyond([*@red.names, *passed.map(&:to_s)])

      def seen? = [stranded, canceled, unrun].none?(&:any?)
    end
  end
end
