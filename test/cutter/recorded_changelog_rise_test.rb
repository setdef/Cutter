# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogRiseTest < RecordTestCase
  ROUNDS = "### Changed\n\n- `invoice total` rounds to cents.\n"
  BREAKS = "### Changed\n\n- **Breaking:** `invoice total` rounds to cents.\n"
  EXPORT = "### Added\n\n- `invoice export` writes a CSV file.\n"
  FIXES = "### Fixed\n\n- `invoice void` keeps the invoice's number.\n- `invoice send` retries.\n"
  BREAKING = "### Changed\n\n- **Breaking:** `invoice export` finds the invoices.\n" \
             "- **Breaking:** `invoice total` rounds to cents.\n"

  def test_leaves_under_unreleased_an_entry_marked_breaking_after_the_tagged_commit
    # As v0.10.5 of Cutter was recorded after a commit marked one of its
    # entries breaking.
    tagged("## [Unreleased]\n\n#{ROUNDS}")

    assert recorded("## [Unreleased]\n\n#{BREAKS}").to_s.start_with?("## [Unreleased]\n\n#{BREAKS}\n## [0.4.0]")
  end

  def test_leaves_under_unreleased_an_entry_moved_under_a_heading_of_more_change_after_the_tagged_commit
    tagged("## [Unreleased]\n\n### Fixed\n\n- `invoice total` rounds to cents.\n")

    assert recorded("## [Unreleased]\n\n#{ROUNDS}").to_s.start_with?("## [Unreleased]\n\n#{ROUNDS}\n## [0.4.0]")
  end

  def test_leaves_under_unreleased_breaking_entries_written_in_the_place_of_released_fixes
    # As v0.10.3 of Cutter was recorded after two commits took out its two
    # fixes and wrote two breaking entries under Changed in their place.
    tagged("## [Unreleased]\n\n#{EXPORT}\n#{FIXES}")

    recorded = recorded("## [Unreleased]\n\n#{EXPORT}\n#{BREAKING}").to_s

    assert recorded.start_with?("## [Unreleased]\n\n#{BREAKING}\n## [0.4.0]")
  end
end
