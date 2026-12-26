# frozen_string_literal: true

require "test_helper"
require "support/carry_per_push_test_case"
require "support/ran_workflow"

class CarryStepPerPushUntestedTest < CarryPerPushTestCase
  def test_starts_both_on_a_line_whose_tip_no_run_tests
    hold(verdicts: UNTESTED)
    published

    assert_equal BOTH, github.requests
  end

  def test_starts_ci_alone_on_a_line_whose_tip_has_a_per_push_run
    @github = RanWorkflow.on(FakeLines, "per-push.yml", **HELD, verdicts: UNTESTED)
    published

    assert_equal BOTH.take(1), github.requests
  end
end
