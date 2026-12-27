# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingPatienceTest < WinGetHearingTestCase
  def setup
    super
    microsoft.failed(46)
  end

  def test_waits_for_a_job_that_goes_on
    microsoft.ran(conclusion: nil)
    hear

    assert_cleared
  end

  def test_waits_until_no_watch_takes_the_run_for_one_of_its_own
    microsoft.ran(created: 4)
    hear

    assert_cleared
  end

  def test_waits_while_another_run_goes_on
    microsoft.goes_on
    hear

    assert_cleared
  end

  def test_waits_while_a_branch_is_red
    hear(RED)

    assert_cleared
  end
end
