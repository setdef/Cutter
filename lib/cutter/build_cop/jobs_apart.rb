# frozen_string_literal: true

require_relative "skipped_batch"

module Cutter
  module BuildCop
    class JobsApart
      def initialize(failure, passes)
        @failure = failure
        @passes = passes
      end

      def instead_of(step)
        # A failure from outside the repository fails its job at every commit, and
        # would hide the commit that broke another job.
        other = going if step.stops?
        other || step
      end

      private

      def going
        # A step may make a revert in the branch's clone, so it looks no further
        # than the first one that goes on.
        @passes.each do |run, seen|
          step = going_for(run, seen)
          return step if step
        end
        nil
      end

      def going_for(run, seen)
        seen.each_job.lazy.map { SkippedBatch.since(run, @failure, it).decision }.find { !it.stops? }
      end
    end
  end
end
