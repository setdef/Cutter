# frozen_string_literal: true

require "test_helper"
require "support/canned_build_cop"
require "support/client_test_case"

class GitHubClientRunsEventsTest < ClientTestCase
  # Seven past two on the afternoon of 2026-11-28 in UTC.
  SINCE = Time.utc(2026, 11, 28, 14, 7)
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?created=%3E%3D2026-11-28T14%3A07%3A00Z&per_page=100".freeze
  PUSHED = CannedBuildCop.ci_run(2, "2" * 40)

  def test_leaves_out_a_pull_request_from_a_forks_branch_of_the_same_name
    fork = CannedBuildCop.ci_run(3, "3" * 40, event: "pull_request", head_repository: { full_name: "ada/invoice" })
    stand_in.on(RUNS, { workflow_runs: [fork, PUSHED] })

    assert_equal({ "trunk" => [2] }, ids)
  end

  def test_counts_the_runs_of_a_push_and_of_a_dispatch_alone
    events = %w[workflow_dispatch schedule merge_group pull_request_target]
    listed = events.each_with_index.map { |event, index| CannedBuildCop.ci_run(index + 3, "3" * 40, event:) }
    stand_in.on(RUNS, { workflow_runs: [*listed, PUSHED] })

    assert_equal({ "trunk" => [3, 2] }, ids)
  end

  private

  def ids = cop.runs("ci.yml", SINCE).transform_values { it.map(&:id) }
end
