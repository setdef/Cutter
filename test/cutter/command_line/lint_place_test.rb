# frozen_string_literal: true

require "test_helper"
require "json"
require "support/lint_test_case"

class LintPlaceTest < LintTestCase
  # Line 3 holds a heading that Cutter doesn't read.
  BREAKING = "## [Unreleased]\n\n### Breaking\n\n- Rounds.\n"

  def test_gives_the_line_and_column_of_a_problem_in_a_changelog_in_text
    add("CHANGELOG.md" => BREAKING)

    assert_match(/\ACHANGELOG.md:3:1: has ### Breaking /, lint[1])
  end

  def test_counts_the_line_from_the_top_of_the_file_past_what_a_comment_hides
    add("CHANGELOG.md" => "# Changelog\n\n<!--\n### Notes\n-->\n\n#{BREAKING}")

    assert_match(/\ACHANGELOG.md:9:1: /, lint[1])
  end

  def test_gives_the_line_and_column_in_json_as_integers
    add("CHANGELOG.md" => BREAKING)

    assert_equal [3, 1], json.values_at("line", "column")
  end

  def test_gives_null_in_json_for_a_problem_with_no_line
    add("CHANGELOG.md" => "# Changelog\n")

    assert_equal [nil, nil], json.values_at("line", "column")
  end

  def test_gives_line_and_col_in_a_github_annotation
    add("CHANGELOG.md" => BREAKING)

    assert_match(/\A::error file=CHANGELOG.md,line=3,col=1::has ### Breaking /, lint("--format", "github")[1])
  end

  def test_gives_no_line_or_col_in_a_github_annotation_of_a_problem_with_no_line
    add("CHANGELOG.md" => "# Changelog\n")

    assert_match(/\A::error file=CHANGELOG.md::has no /, lint("--format", "github")[1])
  end

  private

  def json = JSON.parse(lint("--json")[1]).dig("problems", 0)
end
