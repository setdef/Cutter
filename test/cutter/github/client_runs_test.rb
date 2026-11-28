# frozen_string_literal: true

require "test_helper"
require "support/canned_build_cop"
require "support/client_test_case"

class GitHubClientRunsTest < ClientTestCase
  # Seven past three on the afternoon of 2026-11-28 in UTC+01:00.
  SINCE = Time.new(2026, 11, 28, 15, 7, 0, "+01:00")
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?created=%3E%3D2026-11-28T14%3A07%3A00Z&per_page=100".freeze
  FIRST = CannedBuildCop.ci_run(1, "1" * 40)
  SECOND = CannedBuildCop.ci_run(2, "2" * 40)

  def test_asks_for_the_runs_created_since_the_time_in_utc
    stand_in.on(RUNS, { workflow_runs: [] })

    assert_equal [{}, RUNS], [cop.runs("ci.yml", SINCE), request(0).line]
  end

  def test_keys_each_run_by_its_branch_newest_first
    stand_in.on(RUNS, { workflow_runs: [FIRST, CannedBuildCop.ci_run(3, "3" * 40, head_branch: "v0.4.0"), SECOND] })

    assert_equal({ "v0.4.0" => [3], "trunk" => [2, 1] }, ids)
  end

  def test_follows_the_pages_of_runs
    stand_in.paginate(RUNS, { workflow_runs: [SECOND] }, "/runs-page-2")
    stand_in.on("GET /runs-page-2", { workflow_runs: [FIRST] })

    assert_equal({ "trunk" => [2, 1] }, ids)
  end

  private

  def ids = cop.runs("ci.yml", SINCE).transform_values { it.map(&:id) }
end
