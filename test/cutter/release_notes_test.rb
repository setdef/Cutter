# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleaseNotesTest < ReleaseTestCase
  NEW = "### Added\n\n- `invoice export` writes a CSV file.\n\n### Changed\n\n" \
        "- **Breaking:** `invoice total` rounds to cents, where it kept every digit before.\n"

  def test_writes_the_entries_new_since_the_release_before_as_its_notes
    publish("v0.4.0")

    assert_equal [NEW], github.published.map(&:notes)
  end
end
