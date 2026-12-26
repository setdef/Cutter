# frozen_string_literal: true

require_relative "job_list"

module Cutter
  module BuildCop
    class Answer
      def initialize(shown, wanted)
        @shown = shown
        @wanted = wanted
      end

      def run
        run = @shown.run
        failed.any? ? run.stopped(failed.first) : run
      end

      def failed = @failed ||= JobList.failed(@shown.newest.red).among(@wanted)

      def ended = failed.ended

      def complete?
        # A run that passed or failed says itself how each of its jobs went.
        !@shown.told? && @wanted.any? && @wanted.beyond([*@shown.passes.names, *failed.names]).none?
      end

      def verdict
        return :passes if failed.none?

        # GitHub runs no job again of a run that goes on, so a failure there counts
        # once the run has ended. It keeps a run `cancelled` however a job that ran
        # again in it went, so only the job's times show that it did.
        run.ended? && @shown.twice(failed).any? ? :fails : :untold
      end
    end
  end
end
