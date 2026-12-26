# frozen_string_literal: true

require_relative "job_list"

module Cutter
  module BuildCop
    class RedJobs
      def self.of(jobs) = jobs.empty? ? NeverStarted.new : new(jobs)

      # Where the commits a run tested count from, unless a job that failed in it
      # was skipped in the run that passed.
      LAST_PASS = "since the last passing run"

      # @dynamic since
      attr_reader :since

      def initialize(jobs, judged = jobs, since = LAST_PASS)
        @jobs = jobs
        @judged = judged
        @since = since
      end

      def only(list, since = @since, kind = RedJobs)
        kind.new(@jobs, @judged.select { list.names.include?(it.to_s) }, since)
      end

      def added = failed.named([])

      def failed = ended(@judged, :failed)

      def canceled = ended(@jobs, :canceled)

      def stranded = ended(@jobs, :stranded)

      def names = @jobs.map(&:to_s)

      def started? = true

      def outcome = "failed"

      def again = "It failed again"

      def judging = "the jobs that failed: #{failed}"

      def first_to = "fails #{failed}"

      def listed(url) = "Failed jobs, in #{url}:\n\n#{failed.lines}"

      def to_s = JobList.new(@jobs).to_s

      private

      def ended(jobs, ending) = JobList.new(jobs.select { it.ending == ending })
    end
  end
end

# NeverStarted and NewJobs are RedJobs, which makes them, so only this file
# requires them.
require_relative "never_started"
require_relative "new_jobs"
