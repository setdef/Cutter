# frozen_string_literal: true

require "test_helper"
require "support/left_behind_test_case"

class LeftBehindFoundTest < LeftBehindTestCase
  UNDONE = commit("undone", "revert: x\n\nThis reverts commit #{MADE.sha}.\n")

  def test_takes_it_back_when_its_run_is_older_than_the_runs_that_were_read
    behind(GREEN, older: { 2 => ran("cancelled") })

    assert_taken_back
  end

  def test_takes_it_back_when_somebody_deleted_its_run
    behind(GREEN)

    assert_taken_back
  end

  def test_leaves_a_version_that_is_out
    behind(GREEN, ran("success"), tags: { "v0.4.0" => MADE.sha })

    assert_equal "none", decision.action
  end

  def test_takes_nothing_back_twice
    behind(GREEN, ran("cancelled"), trunk: [PASSED, BROKE, MADE, NEXT, UNDONE])

    assert_equal "none", decision.action
  end

  def test_waits_for_the_tests_of_the_branch_without_it
    behind(ci_run(4, UNDONE, nil), again(3, NEXT, "failure"), ran("failure", attempt: 2),
           jobs: { 2 => [TEST], 3 => [TEST] }, trunk: [PASSED, BROKE, MADE, NEXT, UNDONE])

    assert_equal "none", decision.action, decision.summary
  end
end
