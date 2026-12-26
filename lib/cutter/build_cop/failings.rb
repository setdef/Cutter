# frozen_string_literal: true

module Cutter
  module BuildCop
    class Failings
      def initialize(run, red, github)
        # The branch's run shows how its commit fails as well as a trial does.
        @runs = [run, red].uniq(&:id).select { it.commit == run.commit }
        @github = github
      end

      def before?(pass) = attempts.any? { |jobs| jobs.red.any? { it.before?(pass) } }

      private

      def attempts
        # The first attempt comes first: most often it failed before anything
        # passed, and then GitHub is asked for no other.
        @attempts ||= @runs.flat_map do |run|
          (1..run.attempt.number).map { @github.attempt_jobs(run.id, it) }
        end
      end
    end
  end
end
