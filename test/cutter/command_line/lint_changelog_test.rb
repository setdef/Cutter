# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"
require "support/other_encoding"

class LintChangelogTest < LintTestCase
  READ_ONLY = "under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, " \
              "### Removed, ### Fixed, ### Security"

  def test_reports_a_changelog_with_no_unreleased_heading
    add("CHANGELOG.md" => "# Changelog\n\n## [0.4.0] - 2026-11-02\n")

    assert_equal [1, "CHANGELOG.md: has no ## [Unreleased] heading\n1 problem in 1 file.\n", ""], lint
  end

  def test_reports_a_heading_keep_a_changelog_lacks
    add("CHANGELOG.md" => "## [Unreleased]\n\n### Breaking\n\n- Rounds.\n")

    assert_equal "CHANGELOG.md:3:1: has ### Breaking #{READ_ONLY}\n1 problem in 1 file.\n", lint[1]
  end

  def test_reports_every_problem_of_a_changelog
    add("CHANGELOG.md" => "## [Unreleased]\n\n- Rounds.\n\n### Breaking\n\n- Totals.\n")

    assert_equal "CHANGELOG.md:3:1: lists an entry under ## [Unreleased] before its first ### heading\n" \
                 "CHANGELOG.md:5:1: has ### Breaking #{READ_ONLY}\n2 problems in 1 file.\n", lint[1]
  end

  def test_reports_a_changelog_in_another_encoding
    add("CHANGELOG.md" => "## [Unreleased]\n\n### Added\n\n- ".b + OtherEncoding::CAFE.b)

    assert_equal "CHANGELOG.md: is not UTF-8; save it as UTF-8\n1 problem in 1 file.\n", lint[1]
  end

  def test_reads_a_changelog_in_another_encoding_as_the_release_step_does
    add("CHANGELOG.md" => "## [Unreleased]\n\n### Notes\n\n- ".b + OtherEncoding::CAFE.b)

    assert_equal 2, lint[1].lines.size - 1
  end

  def test_reports_a_folder
    add(SETTINGS => "changelog: docs\n", "docs/CHANGELOG.md" => CHANGELOG)

    assert_equal "docs: is not a file\n1 problem in 1 file.\n", lint[1]
  end
end
