# frozen_string_literal: true

require_relative "attempt_jobs"
require_relative "workflow_runs"

module Cutter
  module GitHub
    module RunReads
      def runs(workflow, since) = WorkflowRuns.new(connection, repository, workflow).since(since)

      def run(id) = get("actions/runs/#{id}").found_json&.then { WorkflowRuns.run(it) }

      def attempt(run, number) = WorkflowRuns.attempt(get("actions/runs/#{run}/attempts/#{number}").json)

      def attempt_jobs(run, attempt) = AttemptJobs.new(connection, repository, run, attempt)
    end
  end
end
