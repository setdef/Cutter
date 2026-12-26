# frozen_string_literal: true

require_relative "attempt_jobs"
require_relative "bisect_branches"
require_relative "history_reads"
require_relative "job_reruns"
require_relative "repository"
require_relative "workflow_runs"

module Cutter
  module GitHub
    class BuildCopClient < Repository
      include HistoryReads

      TOKENLESS = "the build cop got no GitHub token on standard input"

      def initialize(connection, repository, app)
        super(connection, repository)
        @app = app
      end

      def problem = (TOKENLESS if super)

      def app? = @app.given?

      def runs(workflow, since) = WorkflowRuns.new(connection, repository, workflow).since(since)

      def attempt(run, number) = WorkflowRuns.attempt(get("actions/runs/#{run}/attempts/#{number}").json)

      def attempt_jobs(run, attempt) = AttemptJobs.new(connection, repository, run, attempt)

      def rerun_failed_jobs(run) = reruns.failed(run)

      def rerun_job(job) = reruns.one(job)

      def cancel_run(run) = connection.request("POST", "#{repository}/actions/runs/#{run}/cancel").check

      def bisect_branches = refs.names

      def create_branch(branch, commit) = refs.create(branch, commit)

      def create_branch_with_app(branch, commit) = refs(@app.connection).create(branch, commit)

      def delete_branch(branch) = refs.delete(branch)

      private

      def reruns = JobReruns.new(connection, repository)

      def refs(through = connection) = BisectBranches.new(through, repository)
    end
  end
end
