# frozen_string_literal: true

require_relative "../build_cop/started_run"

module Cutter
  module GitHub
    class StartedRuns
      # GitHub names the run's token as the actor of each run it started with
      # workflow_dispatch. A run whose actor it is sends no workflow_run event
      # when it ends, even after a rerun; a run the token only ran again keeps
      # the actor of its push, and sends one. GitHub answers a dispatch with
      # 204 and no run's ID, so the watch finds the runs by this actor.
      TOKEN = "github-actions[bot]"

      def self.started?(json) = json.fetch("status") != "completed" && by_token?(json)

      def self.by_token?(json) = json.dig("actor", "login") == TOKEN

      def self.run(json)
        BuildCop::StartedRun.new(id: json.fetch("id"), branch: json.fetch("head_branch"), url: json.fetch("html_url"))
      end

      def initialize(runs)
        @runs = runs
      end

      def since(time) = @runs.listed(time).select { StartedRuns.started?(it) }.map { StartedRuns.run(it) }
    end
  end
end
