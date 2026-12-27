# frozen_string_literal: true

require "uri"
require_relative "../github/job_reruns"
require_relative "../github/run_jobs"
require_relative "job"

module Cutter
  module WinGet
    class Jobs
      def initialize(connection, repository, workflow, now)
        @connection = connection
        @path = "repos/#{repository}"
        @workflow = URI.encode_uri_component(workflow)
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
        found("per_page=30").any? { it.fetch("status") != "completed" }
      end

      def rerun(job) = GitHub::JobReruns.new(@connection, @path).one(job.id)

      private

      def runs(tag)
        commit = @connection.request("GET", "#{@path}/commits/#{tag}").json.fetch("sha")
        query = URI.encode_www_form(head_sha: commit, per_page: 100)
        found(query).sort_by { it.fetch("id") }.reverse
      end

      def found(query)
        path = "#{@path}/actions/workflows/#{@workflow}/runs?#{query}"
        @connection.request("GET", path).json.fetch("workflow_runs")
      end
    end
  end
end
