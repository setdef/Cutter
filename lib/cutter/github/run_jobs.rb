# frozen_string_literal: true

require_relative "../build_cop/attempt"
require_relative "../build_cop/red_job"
require_relative "../job"

module Cutter
  module GitHub
    class RunJobs
      # The conclusions of a job that leave its run green.
      PASSED = Job::GREEN

      # GitHub's default page size, not the 100 that its lists of lighter
      # objects take. A job object holds each of its steps, and GitHub answered
      # 502 after 11 seconds to a page of 100 jobs of a 107-job run, and 200
      # after 5 seconds to a page of 30 (setdef/Cutter#126).
      PAGE_SIZE = 30

      def self.ending(job)
        return :failed if BuildCop::Attempt::FAILED.include?(job["conclusion"])

        # GitHub cancels a job that no runner took, which has no steps and no
        # runner's name. It also cancels the rest of a matrix once one of its
        # jobs fails, and a job that ran past its time limit.
        job.fetch("steps").any? || !job["runner_name"].to_s.empty? ? :canceled : :stranded
      end

      def self.red_job(job) = BuildCop::RedJob.new(job.fetch("name"), ending(job))

      def self.job(json) = Job.new(json.fetch("id"), json.fetch("name"), json["conclusion"])

      def initialize(connection, repository, run)
        @connection = connection
        @path = "#{repository}/actions/runs/#{run}/#{listing}"
      end

      def all = @connection.request("GET", @path).pages(@connection).flat_map { it.fetch("jobs") }

      def red = all.reject { PASSED.include?(it["conclusion"]) }.map { RunJobs.red_job(it) }

      def passed = all.map { RunJobs.job(it) }.select(&:passed?).map(&:name)

      private

      def listing
        # filter=latest lists the jobs of the run's most recent execution.
        # With filter=all, the jobs of earlier attempts count too, so a job
        # that failed before a rerun would keep the run red.
        "jobs?filter=latest&per_page=#{PAGE_SIZE}"
      end
    end
  end
end
