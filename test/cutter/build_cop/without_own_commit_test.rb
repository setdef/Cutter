# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class WithoutOwnCommitTest < BuildCopTestCase
  # Run 2, for the commit BROKE, made Cutter's commit for v0.4.0, and failed
  # twice.
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")
  UNDONE = commit("undone", "revert: chore: release v0.4.0\n\nThis reverts commit #{MADE.sha}.\n")

  def test_waits_for_the_tests_of_the_branch_without_it
    hold(trunk: [PASSED, BROKE, MADE, UNDONE])

    assert_equal ["none", ""], [decision.action, decision.commit]
  end

  def test_judges_the_commits_once_the_branch_without_it_fails_too
    hold(trunk: [PASSED, BROKE, MADE, UNDONE], jobs: { 2 => [TEST], 3 => [TEST] },
         runs: [again(3, UNDONE, "failure"), *RUNS])

    refute_includes [MADE.sha, UNDONE.sha], decision.commit
    refute_equal "none", decision.action
  end
end
