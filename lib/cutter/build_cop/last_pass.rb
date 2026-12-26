# frozen_string_literal: true

require_relative "red_jobs"

module Cutter
  module BuildCop
    class LastPass
      # @dynamic jobs
      attr_reader :jobs

      def initialize(jobs)
        @jobs = jobs
      end

      def each_job = @jobs.to_a.map { self.class.new(JobList.new([it])) }

      def judging(failure) = failure.judged { it.only(@jobs) }

      def since(failure) = failure.judged { it.only(@jobs, "since #{@jobs} last passed") }

      def how = "in which #{@jobs} passed"

      class None < LastPass
        def judging(failure) = failure.judged { it.only(jobs, it.since, NewJobs) }

        def since(failure) = failure.judged { it.only(jobs, "since the last run without #{jobs}", NewJobs) }

        def how = "in which there was no #{jobs}"
      end
    end
  end
end
