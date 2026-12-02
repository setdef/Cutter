# frozen_string_literal: true

require "test_helper"
require "support/canned_build_cop"
require "support/client_test_case"

class GitHubClientRunTest < ClientTestCase
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?".freeze
  FIRST = CannedBuildCop.ci_run(1, "1" * 40)
  FAILED_AGAIN = FIRST.merge(conclusion: "failure", run_attempt: 2)

  def test_reads_the_commit_a_run_checked_out
    listed(FIRST)

    assert_equal "1" * 40, newest.commit
  end

  def test_links_a_run_to_its_page
    listed(FIRST)

    assert_equal "CI run [1](https://github.com/acme/invoice/actions/runs/1)", newest.to_s
  end

  def test_reads_how_the_latest_attempt_ended
    listed(FAILED_AGAIN)

    assert_predicate newest, :failed?
  end

  def test_reads_how_many_attempts_the_run_has
    listed(FAILED_AGAIN)

    assert_equal 2, newest.attempts
  end

  def test_reads_a_rerun_still_in_progress_as_one_to_wait_for
    listed(FAILED_AGAIN.merge(conclusion: nil))

    assert_predicate newest, :waiting?
  end

  def test_reads_a_run_still_in_progress_as_neither_passed_nor_failed
    listed(FIRST.merge(conclusion: nil))

    refute_predicate newest, :counted?
  end

  private

  def listed(run) = stand_in.on(RUNS, { workflow_runs: [run] })

  def newest = cop.runs("ci.yml", Time.now).fetch("trunk").first
end
