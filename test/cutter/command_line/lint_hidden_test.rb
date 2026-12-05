# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"
require "cutter/command_line/report"

class LintHiddenTest < LintTestCase
  # A changelog path that would move a terminal's cursor, and start a line
  # that GitHub's runner reads as a workflow command, quoted as YAML and
  # Ruby both escape it.
  QUOTED = '"x\e[2J\n::error::y/CHANGELOG.md"'

  def test_quotes_a_file_whose_name_holds_a_control_character
    add(SETTINGS => "changelog: #{QUOTED}\n")

    assert_equal [1, "#{QUOTED}: does not exist\n1 problem in 1 file.\n", ""], lint
  end

  def test_escapes_a_control_character_in_a_problem
    add("CHANGELOG.md" => "# Changelog\n\n## [Unreleased]\n\n### \e[2JAdded\n\n- Reads CSV.\n")

    assert_match(/\ACHANGELOG.md:5:1: has ### \\e\[2JAdded under/, lint[1])
  end

  def test_quotes_a_file_it_cant_read_whose_name_holds_a_control_character
    assert_equal [2, "", "cutter: can't read \"a\\u202Eb.yml\": No such file or directory\n"], lint("a‮b.yml")
  end

  def test_quotes_a_file_whose_name_holds_a_control_character_in_the_line_that_sums_up
    assert_equal "No problems in CHANGELOG.md, \"a\\u202Eb.md\".",
                 Cutter::CommandLine::Report.new([], ["CHANGELOG.md", "a\u202Eb.md"]).summary
  end
end
