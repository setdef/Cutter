# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/init_test_case"
require "cutter/command_line/console"
require "cutter/command_line/question"
require "cutter/command_line/survey"

class InitHiddenTest < InitTestCase
  # A changelog's path that would move a terminal's cursor, and start a
  # line that GitHub's runner reads as a workflow command, and the path quoted.
  CHANGELOG = "x\e[2J\n::error::y/CHANGELOG.md"
  QUOTED = '"x\e[2J\n::error::y/CHANGELOG.md"'

  def test_quotes_a_changelog_whose_path_holds_a_control_character_in_the_question
    err = StringIO.new
    console = Cutter::CommandLine::Console.new({}, StringIO.new, err, Terminal.new("1\n"))
    Cutter::CommandLine::Question.new(console, Cutter::CommandLine::Survey.new([CHANGELOG], %w[v0.1.0 a/v0.1.0])).answer

    assert_equal "The repository has 1 changelog, and tags with the prefix a/:\n  #{QUOTED}\nDoes it release\n  " \
                 "1  one project, with #{QUOTED}\nAnswer 1: ", err.string
  end
end
