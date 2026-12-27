# frozen_string_literal: true

require "test_helper"
require "support/later_commit"
require "support/untagged_test_case"

class ReleaseCommandUntaggedPrereleaseTest < UntaggedTestCase
  # A project with `breaking: pre-release` after v1.4.0, whose changelog at
  # 4f2a9c1 calls for 2.0.0, and so for a pre-release of it.
  RELEASED = InvoiceRepository::RELEASED
  LATER = LaterCommit::TRUNK.fetch("GITHUB_SHA")

  def test_releases_the_next_pre_release_where_a_person_tagged_one_with_no_release
    pre_release(tags: { "v2.0.0-beta.1" => SHA })
    run_untagged({}, record: { tags: ["v2.0.0-beta.2"] })

    assert_equal [["v2.0.0-beta.2"], ""], [github.published.map(&:tag), annotations]
  end

  def test_releases_a_commit_before_a_pre_releases_tag_that_has_no_release
    pre_release(trunk: [RELEASED, SHA, LATER], tags: { "v2.0.0-beta.1" => LATER })
    run_untagged({}, record: { tags: ["v2.0.0-beta.2"] })

    assert_equal [["v2.0.0-beta.2"], ""], [github.published.map(&:tag), annotations]
  end

  def test_releases_nothing_before_a_published_pre_release
    pre_release(trunk: [RELEASED, SHA, LATER], tags: { "v2.0.0-beta.1" => LATER }, releases: ["v2.0.0-beta.1"])
    run_untagged({}, record: { tags: ["v2.0.0-beta.2"] })

    assert_released_nothing_and_notes("v2.0.0-beta.1 is on #{LATER[0, 7]}, which comes after 4f2a9c1, so Cutter " \
                                      "doesn't release v2.0.0-beta.2 from 4f2a9c1: no release comes after a newer one")
  end

  def test_finds_the_pre_release_it_published_on_the_commit_finished
    pre_release(tags: { "v2.0.0-beta.1" => SHA }, releases: ["v2.0.0-beta.1"])
    run_untagged({}, record: { tags: ["v2.0.0-beta.1"] })

    assert_equal [[], "", "tag=v2.0.0-beta.1"], [github.published, annotations, outputs.lines.fetch(2).chomp]
    assert_includes summary, "GitHub has published v2.0.0-beta.1, and its record is finished.\n"
  end

  private

  def pre_release(tags:, releases: [], trunk: [RELEASED, SHA])
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => "breaking: pre-release\n",
                                                        ["CHANGELOG.md", "trunk"] => InvoiceChangelog::TAGGED)
    held(trunk:, tags: { "v1.4.0" => RELEASED, **tags }, releases: ["v1.4.0", *releases], files:)
  end
end
