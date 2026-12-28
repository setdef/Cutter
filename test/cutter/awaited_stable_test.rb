# frozen_string_literal: true

require "test_helper"
require "support/awaited_stable"
require "support/untagged_test_case"

class AwaitedStableReleaseTest < UntaggedTestCase
  WAITING = {
    trunk: AwaitedStable::TRUNK, tags: AwaitedStable::TAGS,
    files: HELD.fetch(:files).merge(["CHANGELOG.md", AwaitedStable::TAGGED] => InvoiceChangelog::RELEASED)
  }.freeze
  NEXT = { tags: ["v2.0.0"] }.freeze

  def test_releases_nothing_past_a_1_0_0_tag_that_is_not_published
    held(**WAITING)
    run_untagged(record: NEXT)

    assert_released_nothing_and_notes("v1.0.0 has no published release, so Cutter releases nothing from 4f2a9c1 " \
                                      "until GitHub publishes one: if the run for v1.0.0 stopped, run its release " \
                                      "job again")
  end

  def test_names_no_release_in_its_outputs
    held(**WAITING)
    run_untagged(record: NEXT)

    assert_equal "published=false\nrecord=false\n", outputs
  end

  def test_releases_past_1_0_0_once_it_is_published
    held(**WAITING, releases: ["v0.3.2", "v1.0.0"])
    run_untagged(record: NEXT)

    assert_equal ["v2.0.0"], github.published.map(&:tag)
  end
end

class AwaitedStableTagsTest < UntaggedTestCase
  def test_holds_nothing_for_a_1_0_0_tag_on_no_commit_of_the_branch
    held(tags: AwaitedStable::TAGS)
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_holds_nothing_for_a_1_0_0_tag_with_a_later_versions_tag_after_it
    # As a project tagged before it released with Cutter, whose older tags
    # GitHub has no release of.
    later = "6c1d2e3#{'0' * 33}"
    trunk = [*AwaitedStable::TRUNK.take(2), later, SHA]
    held(trunk:, tags: AwaitedStable::TAGS.merge("v1.0.1" => later))
    run_untagged(record: { tags: ["v2.0.0"] })

    assert_equal ["v2.0.0"], github.published.map(&:tag)
  end
end
