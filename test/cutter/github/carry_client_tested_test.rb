# frozen_string_literal: true

require "test_helper"
require "cutter/github/carry_client"
require "support/client_test_case"

class GitHubCarryClientTestedTest < ClientTestCase
  TIP = "a" * 40
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?branch=release%2F1.0&head_sha=#{TIP}&per_page=1&event=".freeze

  def test_says_a_tip_whose_newest_run_succeeded_passed
    assert_equal :passed, tested(status: "completed", conclusion: "success")
  end

  def test_says_a_tip_whose_newest_run_failed_or_timed_out_failed
    assert_equal(%i[failed failed], %w[failure timed_out].map { tested(status: "completed", conclusion: it) })
  end

  def test_says_a_tip_whose_newest_run_hasnt_ended_is_running
    assert_equal :running, tested(status: "in_progress", conclusion: nil)
  end

  def test_says_a_tip_with_no_run_or_a_canceled_one_is_untested
    assert_equal %i[untested untested], [tested, tested(status: "completed", conclusion: "cancelled")]
  end

  def test_takes_the_newer_of_a_pushs_run_and_a_dispatched_one
    dispatched = { id: 2, status: "completed", conclusion: "success" }

    assert_equal :passed, tested(dispatched:, id: 1, status: "completed", conclusion: "failure")
  end

  private

  def tested(dispatched: nil, **run)
    stand_in.on("#{RUNS}push", { workflow_runs: run.empty? ? [] : [{ id: 1, **run }] })
    stand_in.on("#{RUNS}workflow_dispatch", { workflow_runs: [dispatched].compact })
    Cutter::GitHub::CarryClient.new(connection, "acme/invoice", "7", app_token("", ""))
                               .tested("ci.yml", "release/1.0", TIP)
  end
end
