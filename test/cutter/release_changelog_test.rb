# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

# Step 4 of the reference's "What a run does", for 1.0.0 and for changelogs
# Cutter can't read.
class ReleaseChangelogTest < ReleaseTestCase
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED

  def test_releases_1_0_0_after_a_0_x_y_release
    assert_nil problem("v1.0.0")
  end

  def test_makes_no_first_release_one_point_zero
    github_with(jobs: PASSED, trunk: [TAGGED], tags: {}, releases: [])

    assert_equal "CHANGELOG.md at 4f2a9c1 calls for 0.1.0, not 1.0.0", problem("v1.0.0")
  end

  def test_stops_when_the_tagged_commit_has_no_changelog
    changelog_at_tag(nil)

    assert_equal "CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your changelog's path", problem
  end

  def test_stops_on_a_changelog_cutter_cannot_read
    changelog_at_tag("# Changelog\n")

    assert_equal "CHANGELOG.md at 4f2a9c1 has no ## [Unreleased] heading", problem
  end

  def test_counts_every_entry_as_new_when_the_release_before_had_no_changelog
    github_with(jobs: PASSED, files: { ["CHANGELOG.md", TAGGED] => InvoiceChangelog::RELEASED })

    assert_equal "CHANGELOG.md at 4f2a9c1 calls for 0.3.3, not 0.4.0", problem
  end

  def test_checks_the_jobs_before_the_version
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")])

    assert_equal "test did not pass in this run, so v0.3.3 is not released", problem("v0.3.3")
  end

  def test_checks_the_version_before_the_release
    github_with(jobs: PASSED, releases: %w[v0.3.2 v0.3.3])

    assert_equal "CHANGELOG.md at 4f2a9c1 calls for 0.4.0, not 0.3.3", problem("v0.3.3")
  end

  private

  def changelog_at_tag(text)
    github_with(jobs: PASSED, files: { ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
                                       ["CHANGELOG.md", TAGGED] => text }.compact)
  end
end
