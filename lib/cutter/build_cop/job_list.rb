# frozen_string_literal: true

require_relative "../series"

module Cutter
  module BuildCop
    class JobList
      def initialize(jobs)
        @jobs = jobs
      end

      def any? = @jobs.any?

      def names = @jobs.map(&:to_s)

      def among(list) = JobList.new(@jobs.select { list.names.include?(it.to_s) })

      def beyond(names) = JobList.new(@jobs.reject { names.include?(it.to_s) })

      def lines = @jobs.map { "- #{it.on_a_line}\n" }.join

      def to_s = Series.new(@jobs.map(&:in_markdown)).to_s
    end
  end
end
