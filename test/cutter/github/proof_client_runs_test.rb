# frozen_string_literal: true

require "test_helper"
require "cutter/github/proof_client"
require "support/client_test_case"

class GitHubProofClientRunsTest < ClientTestCase
  PARENT = "3e1d2c4#{'0' * 33}".freeze
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?head_sha=#{PARENT}&per_page=100".freeze

  def self.runs(id, event, status)
    { workflow_runs: [{ id:, event:, status:, conclusion: nil,
                        html_url: "https://github.com/acme/invoice/actions/runs/#{id}" }] }
  end

  def test_lists_every_run_of_the_workflow_for_a_commit_across_pages
    stand_in.paginate(RUNS, GitHubProofClientRunsTest.runs(6, "workflow_dispatch", "in_progress"), "/runs-page-2")
    stand_in.on("GET /runs-page-2", GitHubProofClientRunsTest.runs(5, "push", "completed"))

    assert_equal [6, 5], runs.map(&:id)
  end

  def test_reads_each_runs_event_and_status
    stand_in.on(RUNS, GitHubProofClientRunsTest.runs(7, "pull_request", "queued"))

    assert_equal([[false, true]], runs.map { [it.of_commit?, it.going?] })
  end

  private

  def runs = Cutter::GitHub::ProofClient.new(connection, "acme/invoice", "7").runs_of("ci.yml", PARENT)
end
