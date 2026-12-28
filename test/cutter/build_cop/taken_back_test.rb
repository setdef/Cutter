# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class TakenBackTest < BuildCopTestCase
  # Run 2, for the commit BROKE, made Cutter's commit for v0.4.0, and failed
  # twice.
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")
  UNDONE = commit("undone", "revert: chore: release v0.4.0\n\nThis reverts commit #{MADE.sha}.\n")

  def test_reverts_cutters_commit_before_it_blames_any_other
    hold(trunk: [PASSED, BROKE, MADE])

    assert_equal ["revert", MADE.sha, "2"], outputs
  end

  def test_says_that_no_other_commit_is_blamed_yet
    hold(trunk: [PASSED, BROKE, MADE])

    assert_includes decision.summary, "takes back its commit for v0.4.0"
  end

  def test_leaves_the_commit_of_a_version_that_is_out
    out = MADE.sha
    hold(trunk: [PASSED, BROKE, MADE], tags: { "v0.4.0" => out })

    refute_equal out, decision.commit
  end

  def test_leaves_the_commit_that_another_run_made_and_still_tests
    other = commit("other", "chore: release v0.4.0\n\n#{PAGE}/9 made this commit.\n")
    hold(trunk: [PASSED, BROKE, other])

    refute_equal other.sha, decision.commit
  end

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

  def test_tells_a_person_when_the_branch_is_green_without_it
    hold(trunk: [PASSED, BROKE, MADE, UNDONE], runs: [ci_run(3, UNDONE, "success"), *RUNS])

    assert_equal ["report", true], [decision.action, decision.stops?]
    assert_includes decision.summary, "passes its tests without Cutter's commit for v0.4.0, and fails them with it"
  end

  def test_has_nothing_to_tell_once_someone_has_pushed_since
    fixed = commit("fixed")
    hold(trunk: [PASSED, BROKE, MADE, UNDONE, fixed], runs: [ci_run(4, fixed, "success"), *RUNS])

    assert_equal "none", decision.action
  end
end
