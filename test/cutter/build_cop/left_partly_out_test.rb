# frozen_string_literal: true

require "test_helper"
require "support/left_behind_test_case"

class LeftPartlyOutTest < LeftBehindTestCase
  # Run 2 made one commit for two packages, and tagged it for one of them.
  BOTH = commit("both", "chore: release invoice/v0.4.0, receipt/v1.3.0\n\n#{PAGE}/2 made this commit.\n")
  OUT = { "invoice/v0.4.0" => BOTH.sha }.freeze

  def test_tells_a_person_when_one_package_is_out_and_another_isnt
    behind(GREEN, ran("cancelled"), trunk: [PASSED, BROKE, BOTH, NEXT], tags: OUT)

    assert_reported(BOTH, "or its `release` job when none failed")
  end

  def test_tells_a_person_of_a_package_that_waits_for_a_run_that_is_gone
    behind(GREEN, trunk: [PASSED, BROKE, BOTH, NEXT], tags: OUT)

    assert_reported(BOTH, "didn't finish the release")
  end

  def test_waits_for_the_run_of_a_version_with_one_package_out
    behind(GREEN, ran(nil), trunk: [PASSED, BROKE, BOTH, NEXT], tags: OUT)

    assert_equal "none", decision.action
  end

  def test_reverts_a_commit_that_a_version_with_a_package_out_has
    hold(trunk: [PASSED, BROKE, BOTH], tags: OUT)

    assert_equal ["revert", BROKE.sha], [decision.action, decision.commit]
  end
end
