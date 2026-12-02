# frozen_string_literal: true

require "test_helper"
require "support/per_push_command_test_case"

class BuildCopPerPushRightTest < PerPushCommandTestCase
  def test_doesnt_fail_a_run_whose_other_step_reverts_after_a_per_push_report
    reported_per_push_run

    assert_equal [0, ""], [command(REVERTING), out.string]
  end

  def test_doesnt_fail_a_run_whose_other_step_runs_failed_jobs_again_after_a_per_push_report
    reported_per_push_run
    hold(runs: [PerPushTestCase.ci_run(2, BROKE, "failure")])

    assert_equal [0, "action=rerun\ncommit=\nrun=2\n"], [command(REVERTING), outputs]
  end

  def test_keeps_the_per_push_reports_reason_but_not_that_the_branch_stays_red
    reported_per_push_run
    command(REVERTING)

    assert_equal [true, false], [summary.match?(/ attempts, so it reverts nothing\.$/), summary.include?("stays red")]
  end
end
