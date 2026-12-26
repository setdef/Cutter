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

      def beside(list) = kept(list) { |job, pass| job.beside?(pass) }

      def outlasted_by(list) = kept(list) { |job, pass| job.outlasts?(pass) }

      def of(list)
        wanted = list.names
        @jobs.find { wanted.include?(it.to_s) }
      end

      private

      def kept(list) = JobList.new(list.to_a.select { |job| @jobs.any? { yield(job, it) } })
    end
  end
end
