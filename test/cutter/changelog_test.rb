# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

class ChangelogTest < ChangelogTestCase
  RELEASED = <<~MARKDOWN
    # Changelog

    All notable changes to this project will be documented in this file.

    ## [Unreleased]

    ### Added

    - `invoice export` writes a CSV file.

    ## [0.3.2] - 2026-11-02

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.

    [unreleased]: https://github.com/acme/invoice/compare/v0.3.2...HEAD
  MARKDOWN

  def test_reads_the_entries_under_unreleased_only
    read(RELEASED)

    assert_equal ["`invoice export` writes a CSV file."], texts
  end

  def test_reads_a_changelog_with_crlf_line_endings_as_one_with_lf
    read(RELEASED.gsub("\n", "\r\n"))

    assert_equal ["`invoice export` writes a CSV file."], texts
  end

  def test_ends_an_entry_at_a_blank_line_of_a_changelog_with_crlf_line_endings
    under("Added", "- Reads CSV.\n\nA summary of the release.\n\n- Writes CSV.\n  Nested.\n".gsub("\n", "\r\n"))

    assert_equal ["Reads CSV.", "Writes CSV.\n  Nested."], texts
  end

  def test_runs_unreleased_to_the_end_of_the_file
    under("Added", "- `invoice export` writes a CSV file.\n\n[unreleased]: https://github.com/acme/invoice\n")

    assert_equal ["`invoice export` writes a CSV file."], texts
  end

  def test_ends_unreleased_at_a_heading_of_the_first_level
    under("Added", "- `invoice export` writes a CSV file.\n\n# Archive\n\n- Older.\n")

    assert_equal ["`invoice export` writes a CSV file."], texts
  end

  def test_takes_an_entry_with_its_continued_and_nested_lines
    under("Added", "- Guidance on:\n  - Format, and\n    how to adopt it.\n\n  - Versioning.\n")

    assert_equal ["Guidance on:\n  - Format, and\n    how to adopt it.\n\n  - Versioning."], texts
  end

  def test_takes_text_right_after_an_entrys_line_into_it
    under("Added", "- Reads CSV\nand TSV.\n")

    assert_equal ["Reads CSV\nand TSV."], texts
  end

  def test_leaves_out_text_after_a_blank_line_and_a_lower_heading
    under("Added", "- Reads CSV.\n\nA summary of the release.\n\n- Writes CSV.\n#### Notes\n\nMore text.\n")

    assert_equal ["Reads CSV.", "Writes CSV."], texts
  end

  def test_takes_each_list_marker_and_drops_spaces_at_the_ends_of_lines
    under("Added", "* Reads CSV.  \n+ Writes CSV.\n-\tPrints.\n")

    assert_equal ["Reads CSV.", "Writes CSV.", "Prints."], texts
  end

  def test_keeps_the_heading_of_each_entry
    under("Added", "- Reads CSV.\n### Fixed\n- Prints.\n")

    assert_equal "### Added\n\n- Reads CSV.\n\n### Fixed\n\n- Prints.\n", notes
  end
end
