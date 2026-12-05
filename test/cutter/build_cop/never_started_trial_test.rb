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

  def test_counts_a_trial_that_never_started_as_failing_when_the_branch_ran_jobs
    failing(THIRD)
    unstarted(SECOND)
    passing(FIRST)
    passing(PARENT)

    assert_equal ["revert", SECOND.sha], [decision.action, decision.commit]
  end

  private

  def unstarted(commit) = tried_with(commit, [1, "failure"], [])
end
