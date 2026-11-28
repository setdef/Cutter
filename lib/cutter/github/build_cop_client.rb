# frozen_string_literal: true

require_relative "history_between"
require_relative "repository"
require_relative "run_jobs"
require_relative "workflow_runs"

module Cutter
  module GitHub
    class BuildCopClient < Repository
      def runs(workflow, since) = WorkflowRuns.new(connection, repository, workflow).since(since)

      def red_jobs(run) = RunJobs.new(connection, repository, run).red

      def commits(base, head) = history.commits(base, head)

      def changed_files(commit) = history.changed_files(commit)

      def rerun_failed_jobs(run)
        connection.request("POST", "#{repository}/actions/runs/#{run}/rerun-failed-jobs").check
      end

      private

      def history = HistoryBetween.new(connection, repository)
    end
  end
end
