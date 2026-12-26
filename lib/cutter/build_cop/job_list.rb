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

      def among(list) = among_names(list.names)

      def passed_in(passes) = among_names(passes.map(&:to_s))

      def outlasting(passes) = JobList.new(@jobs.select { |job| passes.any? { job.outlasts?(it) } })

      def ended = @jobs.filter_map(&:ended).max

      def beyond(names) = JobList.new(@jobs.reject { names.include?(it.to_s) })

      def lines = @jobs.map { "- #{it.on_a_line}\n" }.join

      def to_s = Series.new(@jobs.map(&:in_markdown)).to_s

      private

      def among_names(names) = JobList.new(@jobs.select { names.include?(it.to_s) })
    end
  end
end
