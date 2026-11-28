# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

# What the release at the tagged commit lists that the published release
# before it didn't, in the cases docs/explanation/versions.md's "The release
# before it" tells apart.
class NewChangesTest < ReleaseTestCase
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED
  UPDATE = "- Update dependencies.\n"

  def test_counts_an_entry_with_the_text_of_an_earlier_releases_as_new_after_the_record_commit
    at_release("## [0.3.2] - 2026-11-02\n\n### Fixed\n\n#{UPDATE}", unreleased: UPDATE)

    assert_equal ["Update dependencies."], new_texts
  end

  def test_counts_every_entry_as_new_when_the_dated_heading_has_no_date
    at_release("## [0.3.2]\n\n### Fixed\n\n#{UPDATE}", unreleased: UPDATE)

    assert_equal ["Update dependencies."], new_texts
  end

  def test_counts_every_entry_as_new_when_the_dated_heading_comes_after_other_releases
    at_release("## [0.3.3] - 2026-11-05\n\n## [0.3.2] - 2026-11-02\n\n#{UPDATE}", unreleased: UPDATE)

    assert_equal ["Update dependencies."], new_texts
  end

  def test_takes_away_the_entries_the_earlier_commit_listed_before_the_record_commit
    at_release("", unreleased: "#{UPDATE}- Fix it.\n")

    assert_equal ["Fix it."], new_texts
  end

  def test_takes_away_one_entry_for_each_the_earlier_commit_listed
    at_release("", unreleased: "#{UPDATE}#{UPDATE}")

    assert_equal ["Update dependencies."], new_texts
  end

  def test_counts_a_repeated_entry_as_new_only_as_often_as_the_earlier_commit_lacked_it
    at_release("", unreleased: "#{UPDATE}#{UPDATE}#{UPDATE}", earlier: "#{UPDATE}#{UPDATE}")

    assert_equal ["Update dependencies."], new_texts
  end

  def test_leaves_nothing_new_when_the_earlier_commit_listed_each_entry_as_often
    at_release("", unreleased: "#{UPDATE}#{UPDATE}", earlier: "#{UPDATE}#{UPDATE}")

    assert_empty new_texts
  end

  def test_does_not_take_a_heading_of_another_release_for_the_earlier_ones
    at_release("## [0.3.1] - 2026-10-01\n\n#{UPDATE}", unreleased: UPDATE, earlier: UPDATE)

    assert_empty new_texts
  end

  def test_does_not_take_a_heading_of_a_longer_version_for_the_earlier_ones
    at_release("## [0.3.20] - 2026-10-01\n\n#{UPDATE}", unreleased: UPDATE, earlier: UPDATE)

    assert_empty new_texts
  end

  def test_counts_every_entry_as_new_in_the_first_release
    github_with(trunk: [TAGGED], tags: { "v0.1.0" => TAGGED }, releases: [],
                files: { ["CHANGELOG.md", TAGGED] => changelog("", "#{UPDATE}#{UPDATE}") })

    assert_equal ["Update dependencies.", "Update dependencies."], new_texts
  end

  def test_counts_no_entry_as_new_when_the_tagged_commit_has_no_changelog
    github_with(files: { ["CHANGELOG.md", RELEASED] => changelog("", UPDATE) })

    assert_empty new_texts
  end

  private

  def new_texts = news.changes.map(&:text)

  # v0.3.2 listed `earlier`, and the changelog at the tagged commit has
  # `after_unreleased` after its `## [Unreleased]` section, which lists
  # `unreleased`.
  def at_release(after_unreleased, unreleased:, earlier: UPDATE)
    github_with(files: { ["CHANGELOG.md", RELEASED] => changelog("", earlier),
                         ["CHANGELOG.md", TAGGED] => changelog(after_unreleased, unreleased) })
  end

  def changelog(after_unreleased, entries) = "## [Unreleased]\n\n### Fixed\n\n#{entries}\n#{after_unreleased}"
end
