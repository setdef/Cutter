# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"

class BuildCopPerPushWaitsTest < PerPushTestCase
  def test_waits_for_the_run_of_the_parent_that_hasnt_ended
    pushes(again(12, BROKE, "failure"), ci_run(11, PASSED, nil))

    assert_equal ["none", "**trunk**: per-push run [12](#{PAGE}/12) failed, and per-push run [11](#{PAGE}/11), of " \
                          "its parent, #{PASSED.short}, hasn't passed or failed, so the build cop waits for it."],
                 [decision.action, decision.summary]
  end

  def test_leaves_to_the_ci_workflow_a_run_with_no_run_before_it
    pushes(again(12, BROKE, "failure"))

    assert_equal ["none", "**trunk**: per-push run [12](#{PAGE}/12) failed, and no per-push run came before it on " \
                          "trunk, so the build cop can't judge its commit alone, and leaves it to the CI " \
                          "workflow's runs."], [decision.action, decision.summary]
  end

  def test_leaves_to_the_ci_workflow_a_run_of_several_commits_pushed_together
    hold(trunk: [BEFORE, PASSED, commit("reads TSV"), BROKE])

    assert_equal ["none", "**trunk**: per-push run [12](#{PAGE}/12) failed, and it tested 2 commits, pushed " \
                          "together, so the build cop can't judge its commit alone, and leaves it to the CI " \
                          "workflow's runs."], [decision.action, decision.summary]
  end
end
