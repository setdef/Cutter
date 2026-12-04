# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"

# The help command writes no document, so a format is no option of it.
class CommandLineHelpDocumentTest < CutterTestCase
  def test_refuses_a_format_for_the_help_command
    assert_equal [2, "", "cutter: help takes no --format; run cutter help help to see its options\n"],
                 cutter("help", "--format", "json")
  end

  def test_refuses_json_for_the_help_command
    assert_equal [2, "", "cutter: help takes no --json; run cutter help help to see its options\n"],
                 cutter("help", "--json")
  end

  def test_refuses_json_before_the_help_command
    assert_equal "cutter: help takes no --json; run cutter help help to see its options\n",
                 cutter("--json", "help", "boom").last
  end

  def test_shows_no_help_for_a_refused_option
    assert_equal [2, ""], cutter("help", "boom", "--format", "text").first(2)
  end

  def test_lists_no_format_option_in_the_help_of_the_help_command
    out = cutter("help", "help")[1]

    assert_equal [false, false], [out.include?("--format"), out.include?("--json")]
  end

  def test_still_lists_the_options_every_command_takes_in_the_help_of_the_help_command
    assert_includes cutter("help", "help")[1], "-q, --quiet"
  end

  def test_shows_help_for_a_format_given_with_h
    # clig.dev: help ignores the other words on the line.
    assert_equal 0, cutter("help", "--json", "-h").first
  end
end
