# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class NewChangesRewordedTest < ReleaseTestCase
  def test_counts_an_entry_reworded_with_documentation_before_the_record_commit_as_the_releases
    # As v0.8.0 of Cutter was released for a commit that reworded one of
    # v0.7.0's entries before v0.7.0's record commit moved it.
    reworded("Update dependencies.", "Update every dependency.", "docs/reference/README.md")

    assert_empty news.changes
  end

  def test_counts_an_entry_changed_with_the_code_before_the_record_commit_as_new
    reworded("Round to cents.", "Round to cents, and halves to even.", "lib/invoice.rb")

    assert_equal ["Round to cents, and halves to even."], news.changes.map(&:text)
  end

  def test_counts_an_entry_marked_breaking_before_the_record_commit_as_new
    # As v0.10.5 of Cutter was released before a commit marked one of its
    # entries breaking.
    reworded("Drop Ruby 3.4.", "**Breaking:** Drop Ruby 3.4.", "README.md")
    changes = news.changes
    version = changes.version_after(news.previous.version)

    assert_equal ["### Changed\n\n- **Breaking:** Drop Ruby 3.4.\n", "0.4.0"], [changes.notes, version.to_s]
  end

  private

  def reworded(before, after, path)
    released, tagged = InvoiceRepository::HELD.fetch(:trunk)
    files = { released => before, tagged => after }.to_h do |commit, text|
      [["CHANGELOG.md", commit], "## [Unreleased]\n\n### Changed\n\n- #{text}\n- Fix it.\n"]
    end
    github_with(files:, changed: { tagged => ["CHANGELOG.md", path] })
  end
end
