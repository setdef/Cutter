# frozen_string_literal: true

require "test_helper"
require "tasks/dated_edit"

class DatedEditTest < Minitest::Test
  OLDER = ["## [0.1.0] - 2026-01-01", "", "### Added", "", "- A start."].freeze
  EDITED_OLDER = OLDER.map { it.sub("start", "beginning") }.freeze
  NEW_SECTION = ["## [0.2.0] - 2026-02-02", "", "### Fixed", "", "- A fix.", ""].freeze

  def test_finds_no_problem_when_no_dated_line_changed
    assert_nil DatedEdit.new(OLDER, OLDER, nil).problem
  end

  def test_finds_a_line_that_was_changed
    problem = DatedEdit.new(OLDER, EDITED_OLDER, nil).problem

    assert_match(/move the entry to `## \[Unreleased\]`/, problem)
  end

  def test_finds_a_line_that_was_added_to_a_dated_section
    assert_kind_of String, DatedEdit.new(OLDER, [*OLDER, "- Another."], nil).problem
  end

  def test_finds_a_line_that_was_taken_from_a_dated_section
    assert_kind_of String, DatedEdit.new(OLDER, OLDER.first(3), nil).problem
  end

  def test_finds_a_dated_section_that_a_commit_adds_when_it_is_no_record
    assert_kind_of String, DatedEdit.new(OLDER, [*NEW_SECTION, *OLDER], nil).problem
  end

  def test_finds_no_problem_in_the_record_of_the_release_that_adds_its_heading
    assert_nil DatedEdit.new(OLDER, [*NEW_SECTION, *OLDER], "0.2.0").problem
  end

  def test_finds_no_problem_in_the_record_of_the_first_release
    assert_nil DatedEdit.new([], NEW_SECTION, "0.2.0").problem
  end

  def test_finds_a_record_that_adds_the_heading_of_another_release
    assert_kind_of String, DatedEdit.new(OLDER, [*NEW_SECTION, *OLDER], "0.3.0").problem
  end

  def test_finds_a_record_that_also_changes_an_older_section
    assert_kind_of String, DatedEdit.new(OLDER, [*NEW_SECTION, *EDITED_OLDER], "0.2.0").problem
  end

  def test_finds_a_record_that_adds_two_headings
    assert_kind_of String, DatedEdit.new(OLDER, [*NEW_SECTION, "## [0.1.5] - 2026-01-05", "", *OLDER], "0.2.0").problem
  end

  def test_finds_a_record_that_adds_no_heading_at_all
    assert_kind_of String, DatedEdit.new(OLDER, [*OLDER, "- Another."], "0.2.0").problem
  end

  def test_finds_a_record_that_adds_a_heading_below_the_older_sections
    assert_kind_of String, DatedEdit.new(OLDER, [*OLDER, "", *NEW_SECTION], "0.2.0").problem
  end
end
