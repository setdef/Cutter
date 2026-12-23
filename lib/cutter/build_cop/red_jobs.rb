# frozen_string_literal: true

require_relative "../series"

module Cutter
  module BuildCop
    class RedJobs
      def self.of(jobs) = jobs.empty? ? NeverStarted.new : new(jobs)

      def initialize(jobs)
        @jobs = jobs
      end

      def runnerless? = @jobs.any? && @jobs.all?(&:runnerless?)

      def ran = @jobs.reject(&:runnerless?).map(&:to_s)

      def stranded(names) = RedJobs.new(@jobs.select { it.runnerless? && names.include?(it.to_s) })

      def beyond(names) = RedJobs.new(@jobs.reject { it.runnerless? || names.include?(it.to_s) })

      def to_a = @jobs

      def none? = @jobs.empty?

      def started? = true

      def outcome = "failed"

      def again = "It failed again"

      def judging = "the jobs that failed: #{self}"

      def first_to = "fails #{self}"

      def listed(url) = "Failed jobs, in #{url}:\n\n#{lines}"

      def to_s = Series.new(@jobs.map(&:in_markdown)).to_s

      private

      def lines = @jobs.map { "- #{it.on_a_line}\n" }.join
    end
  end
end

# NeverStarted is a RedJobs, which makes one, so only this file requires it.
require_relative "never_started"
