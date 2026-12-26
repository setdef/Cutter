# frozen_string_literal: true

require "test_helper"
require "support/build_cop_attempt_test_case"

class BuildCopRerunCanceledTest < BuildCopAttemptTestCase
  def test_runs_the_failed_jobs_again_when_the_rerun_was_canceled
    assert_equal ["rerun", "", "2"], outputs
  end

  def test_runs_them_again_when_the_rerun_ended_without_passing_or_failing
    after(again(2, BROKE, "skipped"), [2, 1] => FAILED_FIRST)

    assert_equal "rerun", decision.action
  end

  def test_reports_a_run_whose_second_rerun_was_canceled_too
    after_two_canceled_reruns

    assert_equal ["report", true], [decision.action, decision.stops?]
  end

  def test_leaves_a_run_with_three_attempts_to_a_person
    after_two_canceled_reruns

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. Its 2 reruns didn't show whether its failed jobs fail " \
                 "again. The build cop stops running them again once GitHub has canceled 2 reruns in a row, or none " \
                 "of 3 attempts shows a job that failed, so it reverts nothing. trunk stays red until a person fixes " \
                 "it.", decision.summary
  end

  def test_reverts_nothing_for_a_run_with_three_attempts
    after_two_canceled_reruns
    decision

    assert_empty clones.made
  end
end
