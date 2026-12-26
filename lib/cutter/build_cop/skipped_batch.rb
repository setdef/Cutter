# frozen_string_literal: true

require_relative "batch"
require_relative "bisection"
require_relative "reach"

module Cutter
  module BuildCop
    class SkippedBatch < Batch
      def self.since(run, failure, jobs)
        # The run may have failed at another job.
        super(run, failure.only(jobs, "since #{jobs} last passed"), "in which #{jobs} passed")
      end

      private

      def several(suspects)
        # The commits come from more runs than one, so no workflow's red run
        # shows which of them to blame, not even one that runs for each push.
        Bisection.new(failure, suspects, Reach.of(failure, suspects).trials(failure.guarded.trials)).decision
      end
    end
  end
end
