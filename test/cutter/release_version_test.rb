# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

# Step 4 of the reference's "What a run does": the tag's version is the one
# the changelog calls for.
class ReleaseVersionTest < ReleaseTestCase
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED
  MIDDLE = "7c0d3e1#{'0' * 33}".freeze

  def test_stops_a_tag_of_another_version_than_the_changelog_calls_for
    assert_equal "CHANGELOG.md at 4f2a9c1 calls for 0.4.0, not 0.3.3", problem("v0.3.3")
  end

  def test_stops_when_the_changelog_lists_nothing_new_since_the_release_before
    github_with(jobs: PASSED, files: { ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
                                       ["CHANGELOG.md", TAGGED] => InvoiceChangelog::RELEASED })

    assert_equal "CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2", problem
  end

  def test_makes_the_first_release_zero_point_one
    first_release(InvoiceChangelog::TAGGED)

    assert_equal [nil, "CHANGELOG.md at 4f2a9c1 calls for 0.1.0, not 0.4.0"], [problem("v0.1.0"), problem]
  end

  def test_stops_a_first_release_with_nothing_under_unreleased
    first_release("## [Unreleased]\n")

    assert_equal "CHANGELOG.md at 4f2a9c1 lists nothing under ## [Unreleased]", problem("v0.1.0")
  end

  def test_counts_a_tag_without_a_release_for_the_version
    failed_release_between

    assert_equal [nil, "CHANGELOG.md at 4f2a9c1 calls for 0.5.0, not 0.4.1"], [problem("v0.5.0"), problem("v0.4.1")]
  end

  def test_counts_only_a_published_release_for_what_is_new
    failed_release_between(["CHANGELOG.md", MIDDLE] => InvoiceChangelog::TAGGED)

    assert_nil problem("v0.5.0")
  end

  def test_counts_no_tag_on_the_tagged_commit_itself
    github_with(jobs: PASSED, tags: { "v0.3.2" => RELEASED, "v0.3.3" => TAGGED, "v0.4.0" => TAGGED })

    assert_equal [nil, 1], [problem, github.requests.count(:ancestor?)]
  end

  def test_takes_the_highest_version_by_number_and_skips_other_tags
    github_with(jobs: PASSED, tags: { "v0.9.0" => RELEASED, "v0.10.0" => RELEASED, "nightly" => RELEASED },
                releases: ["v0.10.0"])

    assert_equal "CHANGELOG.md at 4f2a9c1 calls for 0.11.0, not 0.4.0", problem
  end

  private

  def first_release(changelog)
    github_with(jobs: PASSED, trunk: [TAGGED], tags: { "v0.4.0" => TAGGED }, releases: [],
                files: { ["CHANGELOG.md", TAGGED] => changelog })
  end

  # v0.3.2 was released, and the run for v0.4.0 on a commit after it failed,
  # so v0.4.0 has no release. The commits hold the changelogs of
  # InvoiceRepository, and `files` too.
  def failed_release_between(files = {})
    github_with(jobs: PASSED, trunk: [RELEASED, MIDDLE, TAGGED], tags: { "v0.3.2" => RELEASED, "v0.4.0" => MIDDLE },
                files: InvoiceRepository::HELD.fetch(:files).merge(files))
  end
end
