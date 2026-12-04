# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"

class CommandLineCommandHelpTest < CutterTestCase
  def test_shows_the_help_of_the_command_before_h
    status, out, = cutter("boom", "-h")

    assert_equal 0, status
    assert_includes out, "cutter boom answers what the test gives.\n\nUsage:\n  cutter boom [THING...] [OPTION...]"
  end

  def test_runs_no_command_it_shows_the_help_of
    cutter("boom", "--help")

    assert_empty boom_operands
  end

  def test_shows_the_help_of_a_command_for_the_help_command
    assert_includes cutter("help", "boom")[1], "cutter boom answers what the test gives."
  end

  def test_shows_the_help_of_the_help_command
    assert_includes cutter("help", "help")[1], "cutter help shows cutter's help"
  end

  def test_reads_h_after_two_dashes_as_an_operand
    cutter("boom", "--", "-h")

    assert_equal [["-h"]], boom_operands
  end

  def test_shows_its_version
    assert_equal [0, "cutter unreleased\n", ""], cutter("--version")
  end

  def test_shows_its_version_and_runs_no_command
    assert_equal "cutter unreleased\n", cutter("boom", "--version")[1]
    assert_empty boom_operands
  end
end
