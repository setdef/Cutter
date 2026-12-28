# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class NewChangesWrittenTest < ReleaseTestCase
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED
  # v0.3.3 is on a version commit on RELEASED that no branch holds.
  BESIDE = "9c8b7a6#{'0' * 33}".freeze

  def test_gives_the_release_before_when_the_history_holds_its_commit
    github_with

    assert_equal "v0.3.2", written
  end

  def test_gives_an_older_release_until_a_commit_brings_the_version_of_the_one_before
    beside_trunk("## [Unreleased]\n")

    assert_equal "v0.3.2", written
  end

  def test_gives_the_release_that_the_changelog_records
    beside_trunk("## [Unreleased]\n\n## [0.3.3] - 2026-11-05\n")

    assert_equal "v0.3.3", written
  end

  def test_asks_nothing_more_about_a_release_that_the_changelog_records
    beside_trunk("## [Unreleased]\n\n## [0.3.3] - 2026-11-05\n")
    written

    refute_includes github.requests, :in_history?
  end

  private

  def written = news.written.tag.to_s

  def beside_trunk(changelog)
    github_with(tags: { "v0.3.2" => RELEASED, "v0.3.3" => BESIDE }, beside: { BESIDE => RELEASED },
                files: { ["CHANGELOG.md", TAGGED] => changelog })
  end
end
