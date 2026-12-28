# frozen_string_literal: true

require "uri"
require_relative "line_tips"
require_relative "record_client"
require_relative "tip_run"

module Cutter
  module GitHub
    class CarryClient < RecordClient
      include LineTips

      def tested(workflow, branch, commit)
        query = URI.encode_www_form(branch:, head_sha: commit, per_page: 1)
        runs = get("actions/workflows/#{URI.encode_uri_component(workflow)}/runs?#{query}").json
        TipRun.new(runs.fetch("workflow_runs").first || {}).verdict
      end

      def lacks?(tip, commit) = %w[ahead diverged].include?(compared(tip, commit).json.fetch("status"))
    end
  end
end
