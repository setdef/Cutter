# frozen_string_literal: true

require "test_helper"
require "support/left_behind_test_case"
require "support/per_push_test_case"

class UnderOwnCommitTest < LeftBehindTestCase
  # The run that made Cutter's commit still tests it.
  GOING = { 5 => ci_run(5, BROKE, nil) }.freeze

  def test_takes_cutters_commit_back_before_one_that_the_version_has
    hold(trunk: [PASSED, BROKE, other], older: GOING)

    assert_equal ["revert", other.sha, "2"], outputs
  end

  def test_leaves_the_version_alone_while_no_commit_is_to_blame_yet
    hold(trunk: [PASSED, BROKE, other], older: GOING,
         runs: [ci_run(2, BROKE, "failure"), FIRST])

    assert_equal "rerun", decision.action
  end

  def test_reverts_a_commit_that_came_after_the_version
    hold(trunk: [other, PASSED, BROKE], older: GOING)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  private

  def other = commit("other", "chore: release v0.4.0\n\n#{PAGE}/5 made this commit.\n")
end

class PerPushUnderOwnCommitTest < PerPushTestCase
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")
  UNDONE = commit("undone", "revert: x\n\nThis reverts commit #{MADE.sha}.\n")

  def test_takes_cutters_commit_back_first
    hold(trunk: [BEFORE, PASSED, BROKE, MADE])

    assert_equal ["revert", MADE.sha, "12"], outputs
  end

  def test_reverts_the_commit_at_fault_once_cutters_is_gone
    hold(trunk: [BEFORE, PASSED, BROKE, MADE, UNDONE])

    assert_equal ["revert", BROKE.sha, "12"], outputs
  end
end
