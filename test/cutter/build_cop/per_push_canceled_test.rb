# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"

class BuildCopPerPushCanceledTest < PerPushTestCase
  def test_leaves_to_the_ci_workflow_a_run_whose_parents_run_was_canceled
    pushes(again(12, BROKE, "failure"), ci_run(11, PASSED, "cancelled"))

    assert_equal ["none", "**trunk**: per-push run [12](#{PAGE}/12) failed, and per-push run [11](#{PAGE}/11), of " \
                          "its parent, #{PASSED.short}, ended without passing or failing, so the build cop can't " \
                          "judge its commit alone, and leaves it to the CI workflow's runs."],
                 [decision.action, decision.summary]
  end

  def test_waits_for_a_parents_rerun_when_its_first_attempt_was_canceled
    pushes(again(12, BROKE, "failure"), again(11, PASSED, nil))
    hold(attempts: { [11, 1] => Cutter::BuildCop::Attempt.new(1, "cancelled") })

    assert_equal %w[none waits], [decision.action, decision.summary[/waits/]]
  end
end
