# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintGitHubTest < LintTestCase
  PAUSE = /\A::stop-commands::(\h{32})\z/

  def test_writes_each_problem_as_an_error_annotation_on_its_file
    add(SETTINGS => "title: 3\n")

    assert_equal [1, "::error file=.config/cutter.yml,line=1,col=1::title is not a string\n1 problem in 1 file.\n", ""],
                 lint("--format", "github")
  end

  def test_escapes_what_github_reads_in_a_file_name_and_a_message
    add(SETTINGS => "changelog: \"docs/a,b:c%.md\"\n")

    assert_equal "::error file=docs/a%2Cb%3Ac%25.md::does not exist", github.lines.first.chomp
  end

  def test_writes_the_line_that_sums_up_as_text
    assert_equal "No problems in CHANGELOG.md.\n", github
  end

  def test_pauses_workflow_commands_around_a_line_with_a_name_that_could_start_one
    add(SETTINGS => "changelog: \"##[error]x.md\"\n", "##[error]x.md" => CHANGELOG)
    first, line, last = github.lines(chomp: true)

    assert_match PAUSE, first
    assert_equal ["No problems in .config/cutter.yml, ##[error]x.md.", "::#{first[PAUSE, 1]}::"], [line, last]
  end

  def test_leaves_out_the_line_that_sums_up_when_quiet
    assert_equal [0, "", ""], lint("--format", "github", "--quiet")
  end

  private

  def github = lint("--format", "github")[1]
end
