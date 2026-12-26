# frozen_string_literal: true

require "test_helper"
require "support/flaky_test_case"

class BuildCopTidiedLaterTest < FlakyTestCase
  def test_stops_the_try_once_a_later_run_passed
    hold(runs: [ci_run(3, commit("fix"), "success"), again(2, BROKE, "failure"), RUNS.last])

    assert_includes taken, FakeCI::Canceled.new(TRY)
  end

  def test_leaves_a_try_that_no_red_run_of_the_branch_asked_for
    hold(runs: [ci_run(2, BROKE, "success"), RUNS.last])

    assert_equal ["none", []], [decision.action, taken]
  end

  def test_leaves_a_try_alone_when_no_run_before_the_red_one_passed
    hold(runs: [RERUN_PASSED])

    assert_empty taken
  end
end
