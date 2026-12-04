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
end
