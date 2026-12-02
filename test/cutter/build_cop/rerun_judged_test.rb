# frozen_string_literal: true

require "test_helper"
require "support/build_cop_attempt_test_case"

class BuildCopRerunJudgedTest < BuildCopAttemptTestCase
  def test_reverts_when_a_rerun_failed_after_a_canceled_one
    after(attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, "failure")), [2, 2] => CANCELED_SECOND)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_reverts_when_a_rerun_timed_out
    after(again(2, BROKE, "timed_out"), {})

    assert_equal "revert", decision.action
  end

  def test_leaves_the_branch_alone_when_the_rerun_passed
    after(again(2, BROKE, "success"), {})

    assert_equal ["none", "", ""], outputs
  end
end
