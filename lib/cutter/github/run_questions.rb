# frozen_string_literal: true

require "uri"
require_relative "../job"
require_relative "run_jobs"
require_relative "seen_runs"
require_relative "tip_run"

module Cutter
  module GitHub
    module RunQuestions
      def jobs = run_jobs(@run_id)

      def run_jobs(run) = RunJobs.new(connection, repository, run).all.map { JobAnswer.new(it).job }

      def verdict_on(workflow, branch)
        # The run that asks has no verdict yet, whatever its earlier tries had.
        others = newest_runs(workflow, branch).reject { it.fetch("id").to_s == @run_id }
        others.map { TipRun.new(it).verdict }.find { TipRun::VERDICTS.value?(it) }
      end

      def runs_of(workflow, commit) = SeenRuns.new(connection, repository, workflow).of(commit)

      private

      def newest_runs(workflow, branch)
        query = URI.encode_www_form(branch:, per_page: 30)
        get("actions/workflows/#{URI.encode_uri_component(workflow)}/runs?#{query}").json.fetch("workflow_runs")
      end
    end
  end
end
