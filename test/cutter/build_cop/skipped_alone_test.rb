# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopSkippedAloneTest < RetrialTestCase
  # CI ran on PASSED twice, and the second run, the last that passed, skipped
  # the job that failed on BROKE.
  RERUN = ci_run(5, PASSED, "success")

  def initialize(name)
    super
    hold(runs: [RUNS.first, RERUN, RUNS.last], passed: { 5 => ["lint"] })
  end

  def test_reverts_the_one_commit_since_the_job_last_passed
    assert_equal [["revert", BROKE.sha, "2"], true],
                 [outputs, decision.summary.include?("is the only commit it tested since test last passed, while")]
  end

  def test_tries_the_commit_before_beside_the_rerun
    never_tried
    hold(runs: [ci_run(2, BROKE, "failure"), RERUN, RUNS.last])

    assert_equal [*STARTED, FakeCI::Rerun.new(2)], taken
  end

  def test_reports_a_run_of_the_commit_on_which_the_job_last_passed
    hold(runs: [again(2, PASSED, "failure"), RERUN, RUNS.last])

    assert_includes decision.summary, "It tested no commit since CI run [1](#{PAGE}/1), in which test passed."
  end
end
