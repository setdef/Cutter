# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingPatienceTest < WinGetHearingTestCase
  def setup
    super
    microsoft.failed(46)
  end

  def test_waits_for_a_job_that_goes_on
    microsoft.release_run.ran(conclusion: nil)
    hear

    assert_cleared
  end

  def test_waits_until_no_watch_takes_a_run_that_the_runs_token_started_for_one_of_its_own
    microsoft.release_run.ran(created: 4, actor: "github-actions[bot]")
    hear

    assert_cleared
  end

  def test_runs_the_job_of_a_young_run_that_no_watch_follows
    microsoft.release_run.ran(created: 4)
    hear

    assert_equal [RERUN], reruns
  end

  def test_waits_while_another_run_goes_on
    microsoft.release_run.goes_on
    hear

    assert_cleared
  end

  def test_waits_while_a_branch_is_red
    hear(RED)

    assert_cleared
  end
end
