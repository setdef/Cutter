# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class ClientRecentTest < ClientTestCase
  TIP = "c0ffee0".ljust(40, "0").freeze
  RUNS = "GET #{REPO}/actions/workflows/release.yml/runs?branch=release%2F1.0&per_page=30&event=".freeze

  def test_gives_cutters_newest_commits_of_a_branch_by_their_author
    author = "41898282%2Bgithub-actions%5Bbot%5D%40users.noreply.github.com"
    stand_in.on("GET #{REPO}/commits?sha=#{TIP}&author=#{author}&per_page=100",
                [listed(TIP, "revert: x", "3e1d2c4"), listed("3e1d2c4", "chore: release v0.4.0", "4f2a9c1")])

    assert_equal([[TIP, "revert: x"], ["3e1d2c4", "chore: release v0.4.0"]],
                 client.own_commits(TIP).map { [it.sha, it.message] })
  end

  def test_takes_the_verdict_of_the_newest_run_that_ended_with_one
    runs([8, "in_progress", nil], [6, "completed", "cancelled"], [5, "completed", "failure"],
         [4, "completed", "success"])

    assert_equal :failed, client.verdict_on("release.yml", "release/1.0")
  end

  def test_takes_the_newer_verdict_of_a_pushs_run_and_a_dispatched_one
    runs([4, "completed", "failure"], dispatched: [[5, "completed", "success"]])

    assert_equal :passed, client.verdict_on("release.yml", "release/1.0")
  end

  def test_leaves_out_the_run_that_asks
    # Client is of run 7, and an earlier try of it failed.
    runs([7, "completed", "failure"], [4, "completed", "success"])

    assert_equal :passed, client.verdict_on("release.yml", "release/1.0")
  end

  def test_takes_a_run_that_github_couldnt_start_for_a_failure
    runs([5, "completed", "startup_failure"])

    assert_equal :failed, client.verdict_on("release.yml", "release/1.0")
  end

  def test_gives_no_verdict_on_a_branch_with_no_run
    runs

    assert_nil client.verdict_on("release.yml", "release/1.0")
  end

  private

  def runs(*pushed, dispatched: [])
    answer("push", pushed)
    answer("workflow_dispatch", dispatched)
  end

  def answer(event, runs) = stand_in.on("#{RUNS}#{event}", { workflow_runs: runs.map { listed_run(*it) } })

  def listed_run(id, status, conclusion) = { id:, status:, conclusion: }

  def listed(sha, message, parent) = { sha:, commit: { message: }, parents: [{ sha: parent }] }
end
