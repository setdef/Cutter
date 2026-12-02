# frozen_string_literal: true

require "test_helper"
require "support/canned_build_cop"
require "support/client_test_case"

class GitHubClientStartedRunsTest < ClientTestCase
  SINCE = Time.utc(2026, 12, 2, 7, 0, 0)
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?created=%3E%3D2026-12-02T07%3A00%3A00Z&per_page=100".freeze
  TOKEN = { login: "github-actions[bot]" }.freeze
  PERSON = { login: "octocat" }.freeze
  # Runs the token started, a run of a push that it ran again, and a person's.
  LISTED = [
    CannedBuildCop.ci_run(1, "1" * 40, status: "queued", actor: TOKEN),
    CannedBuildCop.ci_run(2, "2" * 40, status: "in_progress", actor: TOKEN, head_branch: "bisect/a"),
    CannedBuildCop.ci_run(3, "3" * 40, status: "completed", actor: TOKEN),
    CannedBuildCop.ci_run(4, "4" * 40, status: "in_progress", actor: PERSON),
    CannedBuildCop.ci_run(5, "5" * 40, status: "queued", actor: PERSON, triggering_actor: TOKEN)
  ].freeze

  def test_lists_the_runs_that_the_runs_token_started_and_that_havent_ended
    stand_in.on(RUNS, { workflow_runs: LISTED })
    started = watch.started("ci.yml", SINCE).map { [it.id, it.branch, it.to_s] }

    assert_equal [[1, "trunk", "run [1](#{CannedBuildCop::PAGE}/1)"], [2, "bisect/a", "run [2](#{CannedBuildCop::PAGE}/2)"]],
                 started
  end

  def test_says_whether_a_run_has_ended
    stand_in.on("GET #{REPO}/actions/runs/1", { id: 1, status: "completed" })
    stand_in.on("GET #{REPO}/actions/runs/2", { id: 2, status: "in_progress" })

    assert_equal [true, false], [watch.ended?(1), watch.ended?(2)]
  end
end
