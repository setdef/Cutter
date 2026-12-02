# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandOutputsTest < BuildCopCommandTestCase
  def test_outputs_the_step_that_acts_after_a_branch_that_only_reports
    # No run of release/1.0 before the red one passed, so the build cop reports it.
    hold(jobs: { 2 => [TEST], 7 => [TEST] })
    runs_on("release/1.0" => [again(7, BROKE, "failure")], "trunk" => RUNS)
    command

    assert_equal ["action=revert\ncommit=#{BROKE.sha}\nrun=2\n", %w[release/1.0 trunk]],
                 [outputs, summary.scan(/^- \*\*(\S+)\*\*/).flatten]
  end

  def test_outputs_the_first_step_that_isnt_none_when_no_step_acts
    # release/1.0 is green, so its step is none, and the red run of trunk gets a report.
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", runner: false)] })
    stranded = attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, "failure"))
    runs_on("release/1.0" => [ci_run(7, PASSED, "success")], "trunk" => [stranded, ci_run(1, PASSED, "success")])
    command

    assert_equal ["action=report\ncommit=\nrun=2\n", %w[release/1.0 trunk]],
                 [outputs, summary.scan(/^- \*\*(\S+)\*\*/).flatten]
  end

  def test_outputs_the_first_of_two_steps_that_only_report
    stranded = Cutter::BuildCop::RedJob.new("test", runner: false)
    hold(jobs: { 2 => [stranded], 7 => [stranded] })
    runs_on("release/1.0" => [attempted(7, BROKE, Cutter::BuildCop::Attempt.new(3, "failure"))],
            "trunk" => [attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, "failure")), ci_run(1, PASSED, "success")])
    command

    assert_equal "action=report\ncommit=\nrun=7\n", outputs
  end
end
