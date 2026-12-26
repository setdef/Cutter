# frozen_string_literal: true

module Cutter
  module BuildCop
    class StoppedRun < SettledRun
      def initialize(job, run, attempt, label, place)
        super(run, attempt, label, place)
        @job = job
      end

      def placed(place) = super.stopped(@job)

      def jobs(_github) = self

      def red = [@job]

      def passed = []

      def skipped = []

      def rerun(github)
        # GitHub would run the jobs that the build cop stopped again too with all
        # of the failed ones.
        github.rerun_job(@job.id)
      end
    end
  end
end
