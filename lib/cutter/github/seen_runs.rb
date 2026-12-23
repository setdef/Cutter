# frozen_string_literal: true

require "uri"
require_relative "../seen_run"

module Cutter
  module GitHub
    class SeenRuns
      def self.run(json)
        SeenRun.new(id: json.fetch("id"), event: json.fetch("event"), status: json.fetch("status"),
                    url: json.fetch("html_url"))
      end

      def initialize(connection, repository, workflow)
        @connection = connection
        @path = "#{repository}/actions/workflows/#{URI.encode_uri_component(workflow)}/runs"
      end

      def of(commit)
        query = URI.encode_www_form(head_sha: commit, per_page: 100)
        pages = @connection.request("GET", "#{@path}?#{query}").pages(@connection)
        pages.flat_map { it.fetch("workflow_runs") }.map { SeenRuns.run(it) }
      end
    end
  end
end
