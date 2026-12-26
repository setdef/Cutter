# frozen_string_literal: true

require_relative "batch"
require_relative "skipped_batch"
require_relative "unseen"

module Cutter
  module BuildCop
    class FailedJobs
      def initialize(failure, pass)
        @failure = failure
        @pass = pass
        @reported = nil
        @tested = Batch.since(pass, failure)
      end

      def decision
        # A run that never started has no job to look for in an earlier run.
        @tested.reverted? || !@failure.red_jobs.started? ? @tested.decision : judged
      end

      def beside(rerun)
        passes.first&.then { |run, jobs| batch(run, jobs).beside(rerun) } || rerun
      end

      private

      def passes = @failure.last_passes(@pass)

      def judged
        passes = self.passes
        # A job that is left to a person doesn't keep a commit that broke another
        # job on the branch.
        passes.lazy.map { |run, jobs| batch(run, jobs).decision }.find { going?(it) } || report(passes.unseen)
      end

      def going?(step)
        @reported ||= step
        !step.stops?
      end

      def report(unseen)
        reported = @reported
        return Unseen.report(@failure, unseen) unless reported

        unseen.any? ? Unseen.new(reported, unseen) : reported
      end

      def batch(run, jobs) = run.id == @pass.id ? @tested.only(jobs) : SkippedBatch.since(run, @failure, jobs)
    end
  end
end
