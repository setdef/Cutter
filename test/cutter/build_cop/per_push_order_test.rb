# frozen_string_literal: true

require "test_helper"
require "support/per_push_command_test_case"

class BuildCopPerPushOrderTest < PerPushCommandTestCase
  def test_judges_a_red_per_push_run_before_a_red_ci_run
    command(PER_PUSH)

    assert_equal ["action=revert\ncommit=#{BROKE.sha}\nrun=12\n", ["- **trunk**: per-push run"]],
                 [outputs, summary.scan(/^- \*\*trunk\*\*: \S+ run/)]
  end

  def test_judges_the_ci_run_when_the_per_push_workflow_is_green
    hold(pushes: { "per-push.yml" => { "trunk" => [PerPushTestCase.ci_run(13, BROKE, "success")] } })
    command(PER_PUSH)

    assert_equal ["action=revert\ncommit=#{BROKE.sha}\nrun=2\n", 2], [outputs, summary.scan("- **trunk**").size]
  end

  def test_decides_for_a_branch_with_per_push_runs_alone
    runs_on({})
    command(PER_PUSH)

    assert_equal "action=revert\ncommit=#{BROKE.sha}\nrun=12\n", outputs
  end

  def test_says_the_per_push_workflow_is_green_on_a_branch_with_no_ci_run
    hold(pushes: { "per-push.yml" => { "trunk" => [PerPushTestCase.ci_run(13, BROKE, "success")] } })
    runs_on({})
    command(PER_PUSH)

    assert_equal ["action=none\ncommit=\nrun=\n", 1], [outputs, summary.scan("- **trunk**").size]
  end
end
