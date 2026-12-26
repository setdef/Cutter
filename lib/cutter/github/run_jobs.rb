# frozen_string_literal: true

require_relative "job_answer"

module Cutter
  module GitHub
    class RunJobs
      # GitHub's default page size, not the 100 that its lists of lighter
      # objects take. A job object holds each of its steps, and GitHub answered
      # 502 after 11 seconds to a page of 100 jobs of a 107-job run, and 200
      # after 5 seconds to a page of 30 (setdef/Cutter#126).
      PAGE_SIZE = 30

      def initialize(connection, repository, run)
        @connection = connection
        @path = "#{repository}/actions/runs/#{run}/#{listing}"
      end

      def all = @connection.request("GET", @path).pages(@connection).flat_map { it.fetch("jobs") }

      def red = answers.select(&:red?).map(&:red_job)

      def passed = answers.select(&:passed?).map(&:passed_job)

      def skipped = answers.select(&:skipped?).map(&:name)

      private

      def answers = all.map { JobAnswer.new(it) }

      def listing
        # filter=latest lists the jobs of the run's most recent execution.
        # With filter=all, the jobs of earlier attempts count too, so a job
        # that failed before a rerun would keep the run red.
        "jobs?filter=latest&per_page=#{PAGE_SIZE}"
      end
    end
  end
end
