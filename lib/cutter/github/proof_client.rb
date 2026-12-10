# frozen_string_literal: true

require "uri"
require_relative "../commit_object"
require_relative "../seen_run"
require_relative "client"
require_relative "tree_listing"

module Cutter
  module GitHub
    class ProofClient < Client
      def commit(sha)
        json = get("git/commits/#{sha}").json
        CommitObject.new(sha, json.fetch("message"), json.fetch("parents").map { it.fetch("sha") })
      end

      def entries(commit) = TreeListing.new(connection, repository).entries(commit)

      def runs_of(workflow, commit)
        query = URI.encode_www_form(head_sha: commit, per_page: 100)
        path = "#{repository}/actions/workflows/#{URI.encode_uri_component(workflow)}/runs?#{query}"
        connection.request("GET", path).pages(connection).flat_map { it.fetch("workflow_runs") }.map do |run|
          SeenRun.new(id: run.fetch("id"), event: run.fetch("event"), status: run.fetch("status"),
                      url: run.fetch("html_url"))
        end
      end
    end
  end
end
