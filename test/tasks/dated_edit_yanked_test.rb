# frozen_string_literal: true

require "test_helper"
require "tasks/dated_edit"

class DatedEditYankedTest < Minitest::Test
  OLDER = ["## [0.2.0] - 2026-02-02", "", "### Fixed", "", "- A fix.", "",
           "## [0.1.0] - 2026-01-01", "", "### Added", "", "- A start."].freeze
  # The heading of 0.2.0 marked as Keep a Changelog marks a yanked release.
  YANKED = OLDER.map { it.sub("2026-02-02", "2026-02-02 [YANKED]") }.freeze

  def test_finds_no_problem_in_yanked_added_to_a_dated_heading
    assert_nil DatedEdit.new(OLDER, YANKED, nil).problem
  end

  def test_finds_no_problem_in_yanked_added_to_two_dated_headings
    both = OLDER.map { it.sub(/(\d{4}-\d{2}-\d{2})\z/, '\1 [YANKED]') }

    assert_nil DatedEdit.new(OLDER, both, nil).problem
  end

  def test_finds_yanked_taken_from_a_heading
    assert_kind_of String, DatedEdit.new(YANKED, OLDER, nil).problem
  end

  def test_finds_yanked_added_anywhere_but_the_end_of_a_dated_heading
    # On an entry, and on a heading before its date.
    marks = [["- A fix.", "- A fix. [YANKED]"], ["[0.2.0]", "[0.2.0] [YANKED]"]]
    problems = marks.map { |line, marked| DatedEdit.new(OLDER, OLDER.map { it.sub(line, marked) }, nil).problem }

    assert_equal [String, String], problems.map(&:class)
  end

  def test_finds_another_change_beside_yanked
    edited = YANKED.map { it.sub("start", "beginning") }

    assert_kind_of String, DatedEdit.new(OLDER, edited, nil).problem
  end

  def test_finds_a_line_added_beside_yanked
    assert_kind_of String, DatedEdit.new(OLDER, [*YANKED, "- Another."], nil).problem
  end

  def test_names_yanked_as_the_one_change_a_dated_section_takes
    assert_match(/except to add `\[YANKED\]` to the end of its heading/,
                 DatedEdit.new(OLDER, [*OLDER, "- Another."], nil).problem)
  end
end
