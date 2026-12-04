# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class NewChangesRewordedTest < ReleaseTestCase
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED

  def test_counts_an_entry_reworded_in_place_before_the_record_commit_as_the_releases
    # As v0.8.0 of Cutter was released for a commit that reworded one of
    # v0.7.0's entries before v0.7.0's record commit moved it.
    github_with(files: { ["CHANGELOG.md", RELEASED] => fixed("- Update dependencies.\n- Fix it.\n"),
                         ["CHANGELOG.md", TAGGED] => fixed("- Update every dependency.\n- Fix it.\n") })

    assert_empty news.changes
  end

  private

  def fixed(entries) = "## [Unreleased]\n\n### Fixed\n\n#{entries}"
end
