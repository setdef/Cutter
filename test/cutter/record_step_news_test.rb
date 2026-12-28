# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepNewsTest < RecordStepTestCase
  def test_dates_only_the_entries_new_since_the_release_before
    # The tagged commit comes before any record of v0.3.2, so its changelog
    # still lists v0.3.2's fix under Unreleased, which the record takes out.
    record

    assert_equal <<~MARKDOWN, pushed_file("CHANGELOG.md")
      ## [Unreleased]

      ## [0.4.0] - 2026-11-27

      ### Added

      - `invoice export` writes a CSV file.

      ### Changed

      - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

      [Unreleased]: https://github.com/acme/invoice/compare/v0.4.0...HEAD
      [0.4.0]: https://github.com/acme/invoice/releases/tag/v0.4.0
    MARKDOWN
  end
end
