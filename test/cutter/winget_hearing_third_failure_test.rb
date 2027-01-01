# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingThirdFailureTest < WinGetHearingTestCase
  THIRD = "Microsoft's check of #{ADDRESS} failed a third time, with the label Internal-Error".freeze

  def test_tells_a_person_after_the_same_failure_a_third_time
    microsoft.failed(46, 40, 30)
    hear

    assert_told THIRD
  end

  def test_tells_a_person_even_while_a_branch_is_red
    microsoft.failed(46, 40, 30)
    hear(RED)

    assert_told THIRD
  end

  def test_counts_no_failure_from_before_the_release
    microsoft.failed(100, 90, 46)
    hear

    assert_equal [RERUN], reruns
  end

  def test_tells_a_person_when_no_run_has_the_job
    microsoft.failed(46)
    microsoft.release_run.ran(conclusion: "skipped")
    hear

    assert_told "GitHub has no run of v0.4.0 any more that has a winget job"
  end
end
