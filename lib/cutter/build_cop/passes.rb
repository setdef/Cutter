# frozen_string_literal: true

require_relative "job_list"

module Cutter
  module BuildCop
    class Passes
      def initialize(jobs)
        @jobs = jobs
      end

      def names = @jobs.map(&:to_s)

      def among(list) = list.named(names)

      def since(failings) = Passes.new(@jobs.select { failings.before?(it) })

      def failed_since(list) = JobList.new(list.to_a.select { |job| @jobs.any? { job.since?(it) } })

      def first_of(list)
        wanted = list.names
        @jobs.select { wanted.include?(it.to_s) }.min_by { it.started.to_i }
      end
    end
  end
end
