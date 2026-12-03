# frozen_string_literal: true

require "test_helper"
require "tasks/dated_sections"

class DatedSectionsTest < Minitest::Test
  CHANGELOG = <<~MARKDOWN
    # Changelog

    ## [Unreleased]

    ### Fixed

    - A pending fix.

    ## [0.2.0] - 2026-02-02

    ### Added

    - A feature.

    ## [0.1.0] - 2026-01-01

    ### Added

    - A start.

    [Unreleased]: https://example.test/compare/v0.2.0...HEAD
    [0.2.0]: https://example.test/releases/tag/v0.2.0
    [0.1.0]: https://example.test/releases/tag/v0.1.0
  MARKDOWN

  def test_lists_every_line_under_a_dated_heading
    assert_equal ["## [0.2.0] - 2026-02-02", "", "### Added", "", "- A feature.", "",
                  "## [0.1.0] - 2026-01-01", "", "### Added", "", "- A start."],
                 DatedSections.new(CHANGELOG).lines
  end

  def test_lists_no_line_of_the_unreleased_section_or_of_the_links_at_the_end
    lines = DatedSections.new(CHANGELOG).lines.join("\n")

    refute_includes lines, "pending"
    refute_includes lines, "example.test"
  end

  def test_lists_nothing_for_a_changelog_with_no_dated_section
    assert_empty DatedSections.new("## [Unreleased]\n\n- Nothing yet.\n").lines
  end

  def test_finds_no_problem_in_a_changelog_with_an_unreleased_heading
    assert_nil DatedSections.new(CHANGELOG).problem
  end

  def test_finds_no_problem_in_no_text_at_all
    assert_nil DatedSections.new("").problem
  end

  def test_finds_a_problem_when_the_unreleased_heading_is_missing
    assert_equal "has no ## [Unreleased] heading", DatedSections.new("## [0.1.0] - 2026-01-01\n\n- A start.\n").problem
  end
end
