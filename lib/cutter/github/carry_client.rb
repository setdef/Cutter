# frozen_string_literal: true

require_relative "line_tips"
require_relative "record_client"
require_relative "run_listing"
require_relative "tip_run"

module Cutter
  module GitHub
    class CarryClient < RecordClient
      include LineTips

      def tested(workflow, branch, commit)
        runs = RunListing.new(connection, repository, workflow).releasing(branch:, head_sha: commit, per_page: 1)
        TipRun.new(runs.first || {}).verdict
      end

      def lacks?(tip, commit) = %w[ahead diverged].include?(compared(tip, commit).json.fetch("status"))
    end
  end
end
