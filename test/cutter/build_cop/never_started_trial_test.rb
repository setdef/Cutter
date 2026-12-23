# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopNeverStartedTrialTest < BisectTestCase
  def test_reverts_the_first_commit_whose_trial_never_started_either
    hold_never_started
    passing(SECOND)
    unstarted(THIRD)

    assert_equal ["revert", THIRD.sha, "2"], outputs
  end

  def test_says_that_commit_is_the_first_that_leaves_ci_unable_to_start
    hold_never_started
    passing(SECOND)
    unstarted(THIRD)

    assert_includes decision.summary, "found that #{THIRD.short} is the first that leaves CI unable to start, so "
  end

  def test_counts_a_trial_that_started_and_failed_as_passing_with_no_rerun
    hold_never_started
    tried_with(SECOND, [1, "failure"], [TEST])
    unstarted(THIRD)

    assert_equal [THIRD.sha, 0], [decision.commit, github.changes.size]
  end

  def test_reports_a_trial_that_never_started_when_the_branch_ran_jobs
    without_test(SECOND, [1, "failure"])
    hold(passed: { 10 => [] })

    assert_equal [["report", "", "2"], []], [outputs, github.changes]
  end

  def test_reverts_the_last_commit_untried_when_every_commit_before_it_let_ci_start
    # GitHub refuses to start a workflow at a commit that breaks it, so a trial
    # there shows nothing more.
    hold_never_started
    passing(SECOND)
    passing(THIRD)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  private

  def unstarted(commit) = tried_with(commit, [1, "failure"], [])
end
