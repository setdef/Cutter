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
end
