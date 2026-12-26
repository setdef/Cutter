# frozen_string_literal: true

require_relative "failings"
require_relative "job_list"
require_relative "last_passes"

module Cutter
  module BuildCop
    class History
      def initialize(run, github)
        @run = run
        @github = github
      end

      def failings(run) = Failings.new(run, @run, @github)

      def last_passes(runs, jobs) = LastPasses.new(runs, @github, jobs)

      def twice(list) = JobList.new(list.to_a.select { again?(it) })

      private

      def again?(job)
        # A job that didn't run again in a later attempt keeps its times.
        started = job.started
        earlier.named([job.to_s]).to_a.any? { it.started != started }
      end

      def earlier
        @earlier ||= JobList.failed((1...@run.attempt.number).flat_map { @github.attempt_jobs(@run.id, it).red })
      end
    end
  end
end
