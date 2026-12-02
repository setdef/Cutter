# frozen_string_literal: true

require_relative "../build_cop/red_job"

module Cutter
  module GitHub
    class RunJobs
      # The conclusions of a job that leave its run green.
      PASSED = %w[success skipped neutral].freeze

      def self.runner?(job)
        # GitHub cancels a job that no runner took, and it has no steps and no
        # runner's name.
        job["conclusion"] != "cancelled" || job.fetch("steps").any? || !job["runner_name"].to_s.empty?
      end

      def initialize(connection, repository, run)
        @connection = connection
        @path = "#{repository}/actions/runs/#{run}/#{listing}"
      end

      def all = @connection.request("GET", @path).pages(@connection).flat_map { it.fetch("jobs") }

      def red
        all.reject { PASSED.include?(it["conclusion"]) }.map do |job|
          BuildCop::RedJob.new(job.fetch("name"), runner: RunJobs.runner?(job))
        end
      end

      private

      def listing = "jobs?filter=latest&per_page=100"
    end
  end
end
