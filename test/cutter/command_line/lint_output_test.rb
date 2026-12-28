# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintOutputTest < LintTestCase
  def test_writes_nothing_when_quiet_and_there_is_no_problem
    assert_equal [0, "", ""], lint("-q")
  end

  def test_writes_each_problem_and_no_count_when_quiet
    add(SETTINGS => "title: 3\n")

    assert_equal [1, ".config/cutter.yml:1:1: title is not a string\n", ""], lint("--quiet")
  end

  def test_counts_the_files_with_problems
    add(SETTINGS => PACKAGES)

    assert_equal "gems/invoice/CHANGELOG.md: does not exist\ngems/receipt/CHANGELOG.md: does not exist\n" \
                 "2 problems in 2 files.\n", lint[1]
  end

  def test_takes_its_options_before_the_command
    add(SETTINGS => "title: 3\n")

    assert_equal [1, ".config/cutter.yml:1:1: title is not a string\n", ""], options_first("-q")
  end

  def test_shows_the_git_command_it_runs_with_debug
    assert_match(/^\+ git -C \S+ rev-parse --show-toplevel$/, lint("--debug").last)
  end

  def test_shows_the_git_command_it_runs_when_debug_is_set
    set("DEBUG" => "1")

    assert_match(/^\+ git -C /, lint.last)
  end

  def test_reads_no_variable_of_a_workflows_step
    read = []
    set(Hash.new { |_values, name| (read << name) && nil })
    lint

    assert_empty read.grep(/\ACUTTER_/)
  end

  def test_shows_the_help_of_lint
    assert_includes cutter("help", "lint")[1], "cutter lint [FILE...] [OPTION...]"
  end

  def test_suggests_lint_for_a_mistyped_command
    assert_equal [2, "", "cutter: unknown command lnit; did you mean lint?\n"], cutter("lnit")
  end

  def test_says_a_directory_needs_a_value
    assert_equal [2, "", "cutter: -C needs a value after it\n"], cutter("lint", "-C")
  end
end
