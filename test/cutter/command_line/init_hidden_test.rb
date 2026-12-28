# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/init_workflows_test_case"
require "cutter/command_line/console"
require "cutter/command_line/question"
require "cutter/command_line/survey"

class InitHiddenTest < InitWorkflowsTestCase
  # A job's name that would move a terminal's cursor, and start a line that
  # GitHub's runner reads as a workflow command, quoted as YAML and Ruby
  # both escape it.
  JOB = '"x\e[2J\n::error::y"'

  # A changelog's path that holds the same, and the path quoted.
  CHANGELOG = "x\e[2J\n::error::y/CHANGELOG.md"
  QUOTED = '"x\e[2J\n::error::y/CHANGELOG.md"'

  def test_quotes_a_job_whose_name_holds_a_control_character
    workflow("ci.yml", BUILD_COP.sub("build-cop:\n", "#{JOB}:\n"))

    assert_includes init[1], "  .github/workflows/ci.yml, job #{JOB}: branches, days\n"
  end

  def test_quotes_a_job_whose_name_holds_a_control_character_in_a_refusal
    workflow("ci.yml", BUILD_COP.sub("build-cop:\n", "#{JOB}:\n"))
    workflow("other.yml", BUILD_COP.sub("days: 0.5", "days: 2"))

    assert_includes init[2], "the #{JOB} job in .github/workflows/ci.yml gives days 0.5"
  end

  def test_quotes_a_changelog_whose_path_holds_a_control_character_in_the_question
    err = StringIO.new
    console = Cutter::CommandLine::Console.new({}, StringIO.new, err, Terminal.new("1\n"))
    Cutter::CommandLine::Question.new(console, Cutter::CommandLine::Survey.new([CHANGELOG], %w[v0.1.0 a/v0.1.0])).answer

    assert_equal "The repository has 1 changelog, and tags with the prefix a/:\n  #{QUOTED}\nDoes it release\n  " \
                 "1  one project, with #{QUOTED}\nAnswer 1: ", err.string
  end
end
