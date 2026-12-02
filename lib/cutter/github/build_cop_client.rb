# frozen_string_literal: true

require_relative "attempt_jobs"
require_relative "bisect_branches"
require_relative "history_between"
require_relative "repository"
require_relative "workflow_runs"

module Cutter
  module GitHub
    class BuildCopClient < Repository
      TOKENLESS = "the build cop got no GitHub token on standard input"

      def initialize(connection, repository, app)
        super(connection, repository)
        @app = app
      end

      def problem = (TOKENLESS if super) || @app.problem

      def app? = @app.given?

      def runs(workflow, since) = WorkflowRuns.new(connection, repository, workflow).since(since)

      def attempt(run, number) = WorkflowRuns.attempt(get("actions/runs/#{run}/attempts/#{number}").json)

      def red_jobs(run, attempt) = AttemptJobs.new(connection, repository, run, attempt).red

      def commits(base, head) = history.commits(base, head)

      def changed_files(commit) = history.changed_files(commit)

      def rerun_failed_jobs(run)
        connection.request("POST", "#{repository}/actions/runs/#{run}/rerun-failed-jobs").check
      end

      def bisect_branches = refs.names

      def create_branch(branch, commit) = refs.create(branch, commit)

      def create_branch_with_app(branch, commit) = refs(@app.connection).create(branch, commit)

      def delete_branch(branch) = refs.delete(branch)

      private

      def history = HistoryBetween.new(connection, repository)

      def refs(through = connection) = BisectBranches.new(through, repository)
    end
  end
end
