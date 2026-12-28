# frozen_string_literal: true

require_relative "../github/job_reruns"
require_relative "../github/run_jobs"
require_relative "../github/run_listing"
require_relative "job"

module Cutter
  module WinGet
    class Jobs
      def initialize(connection, repository, workflow, now)
        @connection = connection
        @path = "repos/#{repository}"
        @listing = GitHub::RunListing.new(connection, @path, workflow)
        @now = now
      end

      # @dynamic now
      attr_reader :now

      def of(tag)
        runs(tag).lazy.filter_map { Job.find(GitHub::RunJobs.new(@connection, @path, it.fetch("id")).all, it) }.first
      end

      def going?
        # The newest runs, which a workflow with one group for a branch would
        # keep waiting for the job.
        @listing.of_any_event(per_page: 30).any? { it.fetch("status") != "completed" }
      end

      def rerun(job) = GitHub::JobReruns.new(@connection, @path).one(job.id)

      private

      def runs(tag)
        commit = @connection.request("GET", "#{@path}/commits/#{tag}").json.fetch("sha")
        @listing.releasing(head_sha: commit, per_page: 100)
      end
    end
  end
end
