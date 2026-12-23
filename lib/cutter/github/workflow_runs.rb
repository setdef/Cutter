# frozen_string_literal: true

require "time"
require "uri"
require_relative "../build_cop/attempt"
require_relative "../build_cop/ci_run"

module Cutter
  module GitHub
    class WorkflowRuns
      def self.run(json)
        BuildCop::CIRun.new(id: json.fetch("id"), commit: json.fetch("head_sha"), url: json.fetch("html_url"),
                            attempt: attempt(json), created: Time.iso8601(json.fetch("created_at")))
      end

      def self.attempt(json) = BuildCop::Attempt.new(json.fetch("run_attempt"), json["conclusion"])

      def initialize(connection, repository, workflow)
        @connection = connection
        @path = "#{repository}/actions/workflows/#{URI.encode_uri_component(workflow)}/runs"
      end

      def since(time)
        newest(time).group_by { it.fetch("head_branch") }.transform_values { |runs| runs.map { WorkflowRuns.run(it) } }
      end

      def listed(time)
        query = URI.encode_www_form(created: ">=#{time.utc.iso8601}", per_page: 100)
        # GitHub refuses a file that is no workflow of the repository, and a
        # token that may not read its runs, the same way each time.
        pages = @connection.request("GET", "#{@path}?#{query}").rejecting.pages(@connection)
        pages.flat_map { it.fetch("workflow_runs") }
      end

      private

      def newest(time)
        # Newest first, whatever order the pages came in.
        listed(time).sort_by { it.fetch("created_at") }.reverse
      end
    end
  end
end
