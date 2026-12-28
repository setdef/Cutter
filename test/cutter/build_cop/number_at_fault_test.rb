# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class NumberAtFaultTest < BuildCopTestCase
  # Run 2, for the commit BROKE, made Cutter's commit for v0.4.0, and failed
  # twice.
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")
  UNDONE = commit("undone", "revert: chore: release v0.4.0\n\nThis reverts commit #{MADE.sha}.\n")

  def test_tells_a_person_when_the_branch_is_green_without_it
    hold(trunk: [PASSED, BROKE, MADE, UNDONE], runs: [ci_run(3, UNDONE, "success"), *RUNS])

    assert_equal ["report", true], [decision.action, decision.stops?]
    assert_includes decision.summary, "passes its tests without Cutter's commit for v0.4.0, and fails them with it"
  end

  def test_has_nothing_to_tell_when_another_run_of_the_same_commit_passes
    hold(runs: [ci_run(3, BROKE, "success"), *RUNS])

    assert_equal "none", decision.action
  end

  def test_has_nothing_to_tell_while_the_tests_of_a_later_push_run
    hold(trunk: [PASSED, BROKE, MADE, UNDONE, commit("fixed")], runs: [ci_run(3, UNDONE, "success"), *RUNS])

    assert_equal "none", decision.action
  end

  def test_has_nothing_to_tell_once_someone_has_pushed_since
    fixed = commit("fixed")
    hold(trunk: [PASSED, BROKE, MADE, UNDONE, fixed], runs: [ci_run(4, fixed, "success"), *RUNS])

    assert_equal "none", decision.action
  end
end
