# frozen_string_literal: true

require "test_helper"
require "json"
require "support/lint_test_case"

class LintSettingsPlaceFormatsTest < LintTestCase
  def test_gives_the_place_in_json_as_integers
    assert_equal [3, 5], place_in("title: Invoice\npackages:\n  - 3\n")
  end

  def test_gives_the_place_of_a_syntax_error_in_json
    assert_equal [2, 3], place_in("title: x\n b: 2\n")
  end

  def test_gives_null_in_json_for_a_problem_about_the_whole_file
    assert_equal [nil, nil], place_in("[]\n")
  end

  def test_gives_the_place_in_a_github_annotation
    add(SETTINGS => "title: 3\n")

    assert_equal "::error file=.config/cutter.yml,line=1,col=1::title is not a string",
                 lint("--format", "github")[1].lines.first.chomp
  end

  private

  def place_in(settings)
    add(SETTINGS => settings)
    JSON.parse(lint("--json")[1]).dig("problems", 0).values_at("line", "column")
  end
end
