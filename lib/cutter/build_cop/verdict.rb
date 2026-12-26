# frozen_string_literal: true

module Cutter
  module BuildCop
    class Verdict
      def initialize(jobs, wanted)
        @jobs = jobs
        @started = wanted.started?
      end

      def fails?
        # A job that failed on the branch and again in a rerun on the trial
        # says the commit fails as the branch did. A run that never started
        # failed no job, so a trial repeats it only by not starting either.
        @started ? @jobs.final? && @jobs.failed? : !@jobs.started?
      end

      def passes? = !@started || (@jobs.final? && seen?)

      private

      def seen? = [@jobs.stranded, @jobs.canceled, @jobs.unrun].none?(&:any?)
    end
  end
end
