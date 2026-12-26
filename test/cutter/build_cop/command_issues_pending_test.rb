# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"
require "support/build_cop_issues_test_case"

class BuildCopCommandIssuesPendingTest < BuildCopIssuesTestCase
  def initialize(name)
    super
    @tracker = FakeTracker.new([open_issue(12, "build-cop trunk")])
  end

  def test_leaves_the_issue_open_while_it_runs_failed_jobs_again
    settle_on(ci_run(2, BROKE, "failure"))

    assert_equal [], tracker.changes
  end

  def test_leaves_the_issue_open_while_it_waits_for_a_rerun
    settle_on(again(2, BROKE, nil), [2, 1] => Cutter::BuildCop::Attempt.new(1, "failure"))

    assert_equal [], tracker.changes
  end

  def test_leaves_the_issue_open_while_it_bisects
    hold(trunk: [PASSED, commit("reads TSV"), BROKE])
    command(ISSUES)

    assert_equal [], tracker.changes
  end

  def test_leaves_the_issue_open_when_no_run_passed_or_failed
    settle_on(ci_run(2, BROKE, "cancelled"))

    assert_equal [], tracker.changes
  end

  def test_closes_the_issue_once_the_branch_is_green
    settle_on(ci_run(2, BROKE, "success"))

    assert_equal [12], closed
  end

  private

  def settle_on(run, attempts = {})
    # The newest run of trunk is `run`, and none before it passed or failed.
    hold(runs: [run], attempts:)
    command(ISSUES)
  end
end
