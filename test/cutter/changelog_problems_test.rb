# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

class ChangelogProblemsTest < ChangelogTestCase
  def test_lists_no_problem_in_a_changelog_it_can_read
    assert_empty problems
  end

  def test_lists_every_problem_in_the_order_of_the_lines
    read("## [Unreleased]\n\n- Rounds.\n\n### Breaking\n\n- Totals.\n\n### Notes\n\n- Reads CSV.\n")
    read_only = "under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, " \
                "### Removed, ### Fixed, ### Security"

    assert_equal ["lists an entry under ## [Unreleased] before its first ### heading",
                  "has ### Breaking #{read_only}", "has ### Notes #{read_only}"], problems
  end

  def test_lists_one_problem_for_a_changelog_without_an_unreleased_heading
    read("# Changelog\n")

    assert_equal ["has no ## [Unreleased] heading"], problems
  end

  def test_gives_its_first_problem_as_the_problem
    read("## [Unreleased]\n\n### Breaking\n\n- Totals.\n\n### Notes\n\n- Reads CSV.\n")

    assert_equal problems.first, problem
  end

  def test_gives_the_line_of_each_heading_and_entry_it_refuses
    read("## [Unreleased]\n\n- Rounds.\n\n### Breaking\n\n- Totals.\n\n### Notes\n\n- Reads CSV.\n")

    assert_equal [3, 5, 9], problem_lines
  end

  def test_gives_the_first_line_of_an_entry_before_the_first_heading_that_has_text_before_it
    read("## [Unreleased]\n\nA summary.\n\n- Rounds.\n- Totals.\n")

    assert_equal [5], problem_lines
  end

  def test_gives_no_line_for_a_changelog_without_an_unreleased_heading
    read("# Changelog\n")

    assert_equal [nil], problem_lines
  end

  def test_counts_the_lines_that_it_hides_and_those_before_the_section
    read("# Changelog\n\n<!--\n### Notes\n-->\n\n## [Unreleased]\n\n```\n### Added\n```\n\n### Notes\n")

    assert_equal [13], problem_lines
  end

  def test_counts_the_lines_of_a_changelog_with_crlf_line_endings_and_a_byte_order_mark
    read("\uFEFF## [Unreleased]\n\n### Notes\n".gsub("\n", "\r\n"))

    assert_equal [3], problem_lines
  end
end
