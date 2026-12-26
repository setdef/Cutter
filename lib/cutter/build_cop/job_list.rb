# frozen_string_literal: true

require_relative "../series"

module Cutter
  module BuildCop
    class JobList
      def self.failed(jobs) = new(jobs.select { it.ending == :failed })

      def initialize(jobs)
        @jobs = jobs
      end

      def any? = @jobs.any?

      def none? = @jobs.none?

      def to_a = @jobs

      def first = @jobs.sort_by { it.started.to_i }.fetch(0)

      def names = @jobs.map(&:to_s)

      def starts
        # A job that didn't run again in a later attempt keeps its times.
        @jobs.map(&:started).uniq
      end

      def among(list) = named(list.names)

      def named(names) = JobList.new(@jobs.select { names.include?(it.to_s) })

      def ended = @jobs.filter_map(&:ended).max

      def beyond(names) = JobList.new(@jobs.reject { names.include?(it.to_s) })

      def lines = @jobs.map { "- #{it.on_a_line}\n" }.join

      def to_s = Series.new(@jobs.map(&:in_markdown)).to_s
    end
  end
end
