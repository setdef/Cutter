# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogTest < RecordTestCase
  def test_moves_the_listed_entries_under_a_dated_heading_above_the_release_before
    changelog = <<~MARKDOWN
      # Changelog

      ## [Unreleased]

      ### Added

      - `invoice export` writes a CSV file.

      ### Changed

      - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

      #{RELEASED}
      [unreleased]: https://github.com/acme/invoice/compare/v0.3.2...HEAD
      [0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2
    MARKDOWN

    assert_equal <<~MARKDOWN, recorded(changelog).to_s
      # Changelog

      ## [Unreleased]

      #{SECTION}
      #{RELEASED}
      [unreleased]: https://github.com/acme/invoice/compare/v0.4.0...HEAD
      #{RELEASE_LINK}
      [0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2
    MARKDOWN
  end

  def test_leaves_an_entry_written_after_the_tagged_commit_under_unreleased
    changelog = <<~MARKDOWN
      ## [Unreleased]

      ### Added

      - `invoice import` reads a CSV file.
      - `invoice export` writes a CSV file.

      ### Changed

      - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

      ### Fixed

      - `invoice void` keeps the invoice's number.
    MARKDOWN

    assert recorded(changelog).to_s.start_with?(<<~MARKDOWN)
      ## [Unreleased]

      ### Added

      - `invoice import` reads a CSV file.

      ### Fixed

      - `invoice void` keeps the invoice's number.

      #{SECTION}
    MARKDOWN
  end

  def test_takes_away_an_entry_reworded_in_place_after_the_tagged_commit
    changelog = <<~MARKDOWN
      ## [Unreleased]

      ### Added

      - `invoice export` writes a CSV file.

      ### Changed

      - **Breaking:** `invoice total` rounds to cents, where 0.3.2 kept every digit.
    MARKDOWN

    assert recorded(changelog).to_s.start_with?("## [Unreleased]\n\n#{SECTION}\n")
  end

  def test_dates_the_release_with_the_day_in_utc
    assert_includes recorded("## [Unreleased]\n").to_s, "## [0.4.0] - 2026-11-27\n"
  end

  def test_lists_an_entry_moved_by_hand_under_the_dated_heading_all_the_same
    changelog = <<~MARKDOWN
      ## [Unreleased]

      ### Added

      - `invoice export` writes a CSV file.
    MARKDOWN

    assert_equal "## [Unreleased]\n\n#{SECTION}\n#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n", recorded(changelog).to_s
  end

  def test_takes_away_as_many_entries_of_one_text_as_the_tagged_commit_listed
    tagged("## [Unreleased]\n\n### Fixed\n\n- Update dependencies.\n")
    changelog = "## [Unreleased]\n\n### Fixed\n\n- Update dependencies.\n- Update dependencies.\n"

    assert_match(/\A## \[Unreleased\]\n\n### Fixed\n\n- Update dependencies\.\n\n## \[0\.4\.0\]/,
                 recorded(changelog).to_s)
  end
end
