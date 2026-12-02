# frozen_string_literal: true

require_relative "repository"
require_relative "started_runs"
require_relative "workflow_runs"

module Cutter
  module GitHub
    class WatchClient < Repository
      def started(workflow, since) = StartedRuns.new(WorkflowRuns.new(connection, repository, workflow)).since(since)

      def ended?(run) = status(run) == "completed"

      private

      def status(run) = connection.request("GET", "#{repository}/actions/runs/#{run}").json.fetch("status")
    end
  end
end
