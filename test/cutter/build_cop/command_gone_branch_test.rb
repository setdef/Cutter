# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandGoneBranchTest < BuildCopCommandTestCase
  GREEN = [ci_run(5, PASSED, "success")].freeze

  def test_puts_trunk_right_beside_a_release_branch_that_is_gone
    @github = FakeCIAttempts.new(**world, runs: { "release/1.0" => GREEN, "trunk" => RUNS, **TRIED })
    command

    assert_equal "action=revert\ncommit=#{BROKE.sha}\nrun=2\n", outputs
  end

  def test_does_nothing_about_a_release_branch_that_is_gone
    # GitHub goes on listing its runs.
    @github = FakeCIAttempts.new(**world, runs: { "release/1.0" => RUNS, "trunk" => GREEN, **TRIED })

    assert_equal [0, "action=none\ncommit=\nrun=\n"], [command, outputs]
    assert_equal [["trunk"], [], []], [summary.scan(/^- \*\*(\S+)\*\*/).flatten, github.changes, tracker.changes]
  end

  def test_asks_for_no_release_branch_when_none_has_runs
    runs_on("trunk" => GREEN)
    command

    refute_includes github.requests, :line_tips
  end
end
