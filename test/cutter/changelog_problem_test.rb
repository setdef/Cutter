# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

class ChangelogProblemTest < ChangelogTestCase
  def test_has_no_problem_with_a_changelog_it_can_read
    assert_nil problem
  end

  def test_has_a_problem_without_an_unreleased_heading
    # The reference: "No line of the changelog is `## [Unreleased]`, with nothing
    # before it on the line."
    read(EXAMPLE.sub("## [Unreleased]", "## Unreleased"))

    assert_equal "has no ## [Unreleased] heading", problem
  end

  def test_has_a_problem_when_a_line_has_more_before_the_unreleased_heading
    read(EXAMPLE.sub("## [Unreleased]", "### [Unreleased]"))

    assert_equal "has no ## [Unreleased] heading", problem
  end

  def test_has_a_problem_when_a_line_has_more_after_the_unreleased_heading
    read(EXAMPLE.sub("## [Unreleased]", "## [Unreleased] and more"))

    assert_equal "has no ## [Unreleased] heading", problem
  end

  def test_lists_nothing_without_an_unreleased_heading
    read("# Changelog\n")

    assert_empty texts
  end

  def test_has_a_problem_with_a_heading_keep_a_changelog_lacks
    under("Breaking", "- `invoice total` rounds to cents.\n")

    assert_equal "has ### Breaking under ## [Unreleased], where Cutter reads only ### Added, ### Changed, " \
                 "### Deprecated, ### Removed, ### Fixed, ### Security", problem
  end

  def test_reads_the_headings_it_knows_beside_one_it_lacks
    under("Added", "- Reads CSV.\n\n### Breaking\n\n- Rounds.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_has_a_problem_with_an_entry_before_the_first_heading
    read("## [Unreleased]\n\n- Rounds.\n\n### Added\n\n- Reads CSV.\n")

    assert_equal "lists an entry under ## [Unreleased] before its first ### heading", problem
  end

  def test_skips_text_before_the_first_heading
    read("## [Unreleased]\n\nA summary.\n\n### Added\n\n- Reads CSV.\n")

    assert_nil problem
  end
end
