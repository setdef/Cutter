# frozen_string_literal: true

require "test_helper"
require "json"
require "support/lint_test_case"

class LintJsonTest < LintTestCase
  EMPTY = { "files" => ["CHANGELOG.md"], "problems" => [], "entries" => [], "places" => nil }.freeze

  def test_writes_one_json_document_of_the_files_and_the_problems
    add(SETTINGS => "changelog: docs/CHANGES.md\n")

    assert_equal({ "files" => [".config/cutter.yml", "docs/CHANGES.md"],
                   "problems" => [{ "file" => "docs/CHANGES.md", "line" => nil, "column" => nil,
                                    "message" => "does not exist" }], "entries" => [], "places" => nil },
                 JSON.parse(lint("--format", "json")[1]))
  end

  def test_exits_as_the_text_does
    add(SETTINGS => "title: 3\n")

    assert_equal [1, ""], lint("--json").values_at(0, 2)
  end

  def test_takes_json_for_format_json
    assert_equal JSON.parse(lint("--format", "json")[1]), JSON.parse(lint("--json")[1])
  end

  def test_writes_an_empty_list_of_problems_when_there_is_none
    assert_equal EMPTY, JSON.parse(lint("--json")[1])
  end

  def test_writes_the_whole_document_when_quiet
    assert_equal EMPTY, JSON.parse(lint("--json", "-q")[1])
  end

  def test_suggests_the_format_a_mistyped_one_is_closest_to
    assert_equal [2, "", "cutter: unknown format jsn; did you mean json?\n"], cutter("lint", "--format", "jsn")
  end

  def test_points_to_the_help_of_lint_for_a_format_it_has_never_heard_of
    assert_equal [2, "", "cutter: unknown format yaml; run cutter help lint to see the formats\n"],
                 cutter("lint", "--format", "yaml")
  end

  def test_takes_no_abbreviation_of_a_format
    assert_equal 2, cutter("lint", "--format", "js").first
  end
end
