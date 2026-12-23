# frozen_string_literal: true

require_relative "red_jobs"

module Cutter
  module BuildCop
    class TrialJobs
      def initialize(run, github, wanted)
        @run = run
        @jobs = run.jobs(github)
        # The jobs that failed on the branch.
        @wanted = wanted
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

      def failed? = @wanted.ran.intersect?(@red.ran)

      def stranded = @red.stranded(@wanted.ran)

      def unrun = @wanted.beyond([*@red.to_a.map(&:to_s), *@jobs.passed])

      def seen? = stranded.none? && unrun.none?
    end
  end
end
