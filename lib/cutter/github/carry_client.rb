# frozen_string_literal: true

require "time"
require "uri"
require_relative "history_between"
require_relative "record_client"
require_relative "repository_path"
require_relative "tip_run"

module Cutter
  module GitHub
    class CarryClient < RecordClient
      HEADS = "refs/heads/"

      def line_tips(prefix)
        path = "#{repository}/git/matching-refs/#{RepositoryPath.new("heads/#{prefix}release")}/?per_page=100"
        refs = connection.request("GET", path).pages(connection).flatten
        refs.to_h { [it.fetch("ref").delete_prefix(HEADS), it.fetch("object").fetch("sha")] }
      end

      def tested(workflow, branch, commit)
        query = URI.encode_www_form(branch:, head_sha: commit, per_page: 1)
        runs = get("actions/workflows/#{URI.encode_uri_component(workflow)}/runs?#{query}").json
        TipRun.new(runs.fetch("workflow_runs").first || {}).verdict
      end

      def published_at(tag) = get("releases/tags/#{tag}").found_json&.then { Time.iso8601(it.fetch("published_at")) }

      def lacks?(tip, commit) = %w[ahead diverged].include?(comparison(tip, commit))

      def commits(base, head) = HistoryBetween.new(connection, repository).commits(base, head)
    end
  end
end
