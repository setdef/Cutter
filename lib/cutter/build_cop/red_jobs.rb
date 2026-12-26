# frozen_string_literal: true

require_relative "job_list"

module Cutter
  module BuildCop
    class RedJobs
      def self.of(jobs) = jobs.empty? ? NeverStarted.new : new(jobs)

      def initialize(jobs)
        @jobs = jobs
      end

      def failed = ended(:failed)

      def canceled = ended(:canceled)

      def stranded = ended(:stranded)

      def runnerless? = @jobs.any? && @jobs.all? { it.ending == :stranded }

      def names = @jobs.map(&:to_s)

      def started? = true

      def outcome = "failed"

      def again = "It failed again"

      def judging = "the jobs that failed: #{failed}"

      def first_to = "fails #{failed}"

      def since = "since the last passing run"

      def listed(url) = "Failed jobs, in #{url}:\n\n#{failed.lines}"

      def to_s = JobList.new(@jobs).to_s

      private

      def ended(ending) = JobList.new(@jobs.select { it.ending == ending })
    end
  end
end

# NeverStarted is a RedJobs, which makes one, so only this file requires it.
require_relative "never_started"
