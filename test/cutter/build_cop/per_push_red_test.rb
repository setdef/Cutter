# frozen_string_literal: true

require "test_helper"
require "support/per_push_command_test_case"

class BuildCopPerPushRedTest < PerPushCommandTestCase
  def test_leaves_a_branch_red_when_no_step_acts_on_it
    reported_per_push_run
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", runner: false)], 12 => [TEST] })

    assert_equal [1, 2], [command(REVERTING), out.string.scan(/^::error::\*\*trunk\*\*/).size]
  end

  def test_leaves_a_branch_red_when_the_other_step_waits
    reported_per_push_run
    hold(runs: [PerPushTestCase.ci_run(13, BROKE, "success")])

    assert_equal [1, 1], [command(REVERTING), out.string.scan(/^::error::\*\*trunk\*\*/).size]
  end
end
