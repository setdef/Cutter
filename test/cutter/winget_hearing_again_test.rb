# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingAgainTest < WinGetHearingTestCase
  def test_runs_the_job_again_after_a_check_failed_that_may_pass
    microsoft.failed(46)
    hear

    assert_equal [[RERUN], []], [reruns, desk.concerns]
  end

  def test_runs_it_once_for_each_failure
    microsoft.failed(46)
    microsoft.release_run.ran(started_at: MicrosoftAnswers.ago(45))
    hear

    assert_cleared
  end

  def test_runs_it_again_after_a_push_canceled_it
    microsoft.failed(46)
    microsoft.release_run.ran(started_at: MicrosoftAnswers.ago(45), conclusion: "cancelled")
    hear

    assert_equal [RERUN], reruns
  end
end
