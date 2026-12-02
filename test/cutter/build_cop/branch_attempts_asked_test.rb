# frozen_string_literal: true

require "test_helper"
require "support/build_cop_attempt_test_case"

class BuildCopBranchAttemptsAskedTest < BuildCopAttemptTestCase
  def test_asks_for_one_attempt_when_the_attempt_before_the_latest_failed
    decision

    assert_equal 1, github.requests.count(:attempt)
  end

  def test_asks_for_each_attempt_down_to_the_one_that_failed
    after(attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, "cancelled")),
          [2, 2] => CANCELED_SECOND, [2, 1] => FAILED_FIRST)
    decision

    assert_equal 2, github.requests.count(:attempt)
  end

  def test_asks_for_no_attempt_of_a_run_whose_latest_attempt_ended_failed
    hold(runs: RUNS)
    decision

    assert_equal 0, github.requests.count(:attempt)
  end

  def test_asks_for_no_attempt_of_a_first_attempt_that_hasnt_finished
    hold(runs: [ci_run(3, PASSED, nil), *RUNS])
    decision

    assert_equal 0, github.requests.count(:attempt)
  end
end
