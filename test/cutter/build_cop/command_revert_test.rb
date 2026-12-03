# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"
require "cutter/build_cop/refused"

class BuildCopCommandRevertTest < BuildCopCommandTestCase
  REVERT = { "CUTTER_REVERT" => "true" }.freeze

  def test_reverts_and_starts_ci
    assert_equal [0, [FakeCI::Started.new("ci.yml", "trunk")]], [command(REVERT), github.changes]
  end

  def test_says_it_took_each_step
    command(REVERT)

    assert_equal "The build cop took each step below.", summary.lines.first.chomp
  end

  def test_fails_for_a_report_and_says_why
    hold_stranded(Cutter::BuildCop::RedJob.new("test", runner: false))

    assert_equal [1, 1], [command(REVERT), out.string.scan(/^::error::\*\*trunk\*\*/).size]
  end

  def test_fails_when_a_step_couldnt_be_taken_and_says_why
    @clones = FakeClones.new(problem: Cutter::BuildCop::Refused.new("trunk moved"))

    assert_equal [1, "::error::trunk moved\n", "- trunk moved"], [command(REVERT), out.string, summary.lines.last.chomp]
  end
end
