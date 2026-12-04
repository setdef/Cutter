# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"

class CommandLineMistakeTest < CutterTestCase
  def test_suggests_the_command_a_mistyped_one_is_closest_to
    assert_equal [2, "", "cutter: unknown command bomo; did you mean boom?\n"], cutter("bomo")
  end

  def test_runs_no_command_for_a_mistyped_one
    cutter("bomo")

    assert_empty boom_operands
  end

  def test_says_where_to_see_the_commands_when_none_is_close
    assert_equal "cutter: unknown command zzz; run cutter help to see the commands\n", cutter("zzz").last
  end

  def test_takes_no_abbreviation_of_a_command
    assert_equal 2, cutter("bo").first
  end

  def test_suggests_the_option_a_mistyped_one_is_closest_to
    assert_equal [2, "", "cutter: unknown option --verison; did you mean --version?\n"], cutter("--verison")
  end

  def test_says_where_to_see_the_options_when_none_is_close
    assert_equal "cutter: unknown option --zzz; run cutter help to see the options\n", cutter("--zzz").last
  end

  def test_says_where_to_see_the_formats_of_the_command_when_none_is_close
    assert_equal [2, "", "cutter: unknown format yaml; run cutter help boom to see the formats\n"],
                 cutter("boom", "--format", "yaml")
  end

  def test_suggests_the_format_a_mistyped_one_is_closest_to
    assert_equal "cutter: unknown format jsn; did you mean json?\n", cutter("boom", "--format", "jsn").last
  end

  def test_takes_no_abbreviation_of_an_option
    assert_equal 2, cutter("--vers").first
  end

  def test_runs_no_command_with_a_mistyped_option
    cutter("boom", "--verison")

    assert_empty boom_operands
  end

  def test_says_an_option_takes_no_value
    assert_equal "cutter: --version takes no value; leave out =1\n", cutter("--version=1").last
  end

  def test_suggests_the_command_a_mistyped_one_is_closest_to_for_help
    assert_equal [2, "", "cutter: unknown command bomo; did you mean boom?\n"], cutter("help", "bomo")
  end

  def test_takes_one_command_at_most_for_help
    assert_equal "cutter: help takes one command at most\n", cutter("help", "boom", "help").last
  end
end
