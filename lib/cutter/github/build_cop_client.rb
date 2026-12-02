# frozen_string_literal: true

require_relative "attempt_jobs"
require_relative "branch_refs"
require_relative "history_between"
require_relative "repository"
require_relative "workflow_runs"

module Cutter
  module GitHub
    class BuildCopClient < Repository
      def runs(workflow, since) = WorkflowRuns.new(connection, repository, workflow).since(since)

      def attempt(run, number)
        WorkflowRuns.attempt(connection.request("GET", "#{repository}/actions/runs/#{run}/attempts/#{number}").json)
      end

      def red_jobs(run, attempt) = AttemptJobs.new(connection, repository, run, attempt).red

      def commits(base, head) = history.commits(base, head)

      def changed_files(commit) = history.changed_files(commit)

      def rerun_failed_jobs(run)
        connection.request("POST", "#{repository}/actions/runs/#{run}/rerun-failed-jobs").check
      end

      def bisect_branches = refs.starting("bisect/")

      def create_branch(branch, commit) = refs.create(branch, commit)

      def delete_branch(branch) = refs.delete(branch)

      private

      def history = HistoryBetween.new(connection, repository)

      def refs = BranchRefs.new(connection, repository)
    end
  end
end
