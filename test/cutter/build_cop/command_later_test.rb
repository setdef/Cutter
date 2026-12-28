# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"
require "cutter/build_cop/later"

class BuildCopCommandLaterTest < BuildCopCommandTestCase
  REVERT = { "CUTTER_REVERT" => "true" }.freeze

  def initialize(name)
    super
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later.new("trunk moved; its next run decides again"))
  end

  def test_succeeds_and_warns_when_a_later_run_decides_again
    assert_equal [0, "::warning::trunk moved; its next run decides again\n"], [command(REVERT), out.string]
  end

  def test_says_in_the_summary_what_the_next_run_does
    command(REVERT)

    assert_equal "- trunk moved; its next run decides again", summary.lines.last.chomp
  end

  def test_writes_the_outputs_of_the_step_it_took
    command(REVERT)

    assert_equal "action=revert\ncommit=#{BROKE.sha}\nrun=2\n", outputs
  end
end
