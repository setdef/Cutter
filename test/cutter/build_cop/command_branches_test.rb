# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandBranchesTest < BuildCopCommandTestCase
  GREEN = [ci_run(5, PASSED, "success")].freeze

  def test_reads_the_runs_of_the_ci_workflow_since_the_days_input
    command("CUTTER_CI_WORKFLOW" => "test.yml", "CUTTER_DAYS" => "1.5")

    assert_equal FakeCI::Listed.new("test.yml", Time.utc(2026, 11, 27, 3, 7, 0)), github.requests.first
  end

  def test_decides_for_each_guarded_branch_by_name
    runs_on("trunk" => GREEN, "v0.4.0" => GREEN, "release/1.0" => GREEN, "bisect/a" => GREEN)
    command

    assert_equal %w[release/1.0 trunk], summary.scan(/^- \*\*(\S+)\*\*/).flatten
  end

  def test_outputs_the_step_of_the_first_branch_with_one
    runs_on("release/1.0" => GREEN, "trunk" => RUNS, **TRIED)
    command

    assert_equal "action=revert\ncommit=#{BROKE.sha}\nrun=2\n", outputs
  end

  def test_outputs_none_when_every_branch_is_green
    runs_on("trunk" => GREEN)

    assert_equal [0, "action=none\ncommit=\nrun=\n"], [command, outputs]
  end

  def test_says_so_when_no_guarded_branch_has_a_run
    runs_on("v0.4.0" => GREEN)

    assert_equal [0, "action=none\ncommit=\nrun=\n", "No CI run of ci.yml on a branch the build cop guards, trunk " \
                                                     "release/\\*, began in the last 3 days.\n"],
                 [command, outputs, summary]
  end
end
