# frozen_string_literal: true

require "test_helper"
require "support/per_push_command_test_case"

class BuildCopPerPushActsTest < PerPushCommandTestCase
  Attempt = Cutter::BuildCop::Attempt

  def test_judges_the_ci_run_too_when_the_per_push_step_is_a_report
    reported_per_push_run
    command(PER_PUSH)

    assert_equal %w[per-push CI], workflows_judged
  end

  def test_gives_the_outputs_of_the_ci_step_that_acts_after_a_per_push_report
    reported_per_push_run
    command(PER_PUSH)

    assert_equal "action=revert\ncommit=#{BROKE.sha}\nrun=2\n", outputs
  end

  def test_gives_the_outputs_of_the_first_step_when_no_step_acts
    reported_per_push_run
    hold(runs: [PerPushTestCase.ci_run(13, BROKE, "success")])
    command(PER_PUSH)

    assert_equal "action=report\ncommit=\nrun=12\n", outputs
  end

  def test_leaves_the_ci_run_to_a_later_run_when_the_per_push_step_runs_failed_jobs_again
    pushes(PerPushTestCase.ci_run(12, BROKE, "failure"))
    command(PER_PUSH)

    assert_equal ["action=rerun\ncommit=\nrun=12\n", %w[per-push]], [outputs, workflows_judged]
  end

  private

  def reported_per_push_run
    # The per-push run's third attempt was canceled, as its second was, so
    # the build cop reports the run, and takes no action on GitHub.
    pushes(PerPushTestCase.attempted(12, BROKE, Attempt.new(3, "cancelled")))
    hold(attempts: { [12, 2] => Attempt.new(2, "cancelled"), [12, 1] => Attempt.new(1, "failure") })
  end

  def pushes(run)
    passed = PerPushTestCase.ci_run(11, PASSED, "success")
    hold(pushes: { "per-push.yml" => { "trunk" => [run, passed] } })
  end

  def workflows_judged = summary.scan(/^- \*\*trunk\*\*: (per-push|CI) run/).flatten
end
