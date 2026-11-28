# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandTest < BuildCopCommandTestCase
  def test_says_what_it_would_do_and_changes_nothing_without_revert
    assert_equal [0, "action=revert\ncommit=#{BROKE.sha}\nrun=2\n", "", []],
                 [command, outputs, out.string, github.changes]
  end

  def test_writes_each_branchs_step_under_what_it_did_with_them
    command

    assert_equal "With `revert: false`, the build cop changed nothing: each step below is what it would take.\n\n" \
                 "- **trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit " \
                 "it tested since the last passing run, so the build cop reverts it, pushes the revert to trunk, " \
                 "and starts CI there.\n", summary
  end

  def test_succeeds_for_a_report_without_revert
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", runner: false)] })

    assert_equal [0, "action=report\ncommit=\nrun=2\n", ""], [command, outputs, out.string]
  end
end
