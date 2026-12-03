# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedResumeTest < UntaggedTestCase
  # Trunk's changelog once v0.4.0's record commit is on it, after v0.3.2's.
  RECORDED = "#{InvoiceChangelog::RECORDED}\n## [0.3.2] - 2026-11-01\n".freeze

  def test_publishes_from_a_tag_of_the_version_on_the_commit_and_makes_none
    held(tags: InvoiceRepository::HELD.fetch(:tags))
    run_untagged

    assert_equal [[], ["v0.4.0"]], [github.created, github.published.map(&:tag)]
  end

  def test_goes_on_to_record_a_release_it_published_before
    held(**InvoiceRepository::UNRECORDED)
    run_untagged

    assert_equal [[], "record-tag=v0.4.0\nrecord-commit=#{SHA}\npublished=false\nrecord=true\n"],
                 [github.published, outputs.lines.drop(3).join]
  end

  def test_has_nothing_to_do_for_a_release_it_published_and_recorded
    recorded = InvoiceRepository::RECORDED
    held(**recorded, files: recorded.fetch(:files).merge(["CHANGELOG.md", "trunk"] => RECORDED))

    status = run_untagged

    assert_equal [0, [], "published=false\nrecord=false\n"], [status, github.published, outputs.lines.drop(3).join]
  end

  def test_says_that_a_release_it_published_and_recorded_is_finished
    recorded = InvoiceRepository::RECORDED
    held(**recorded, files: recorded.fetch(:files).merge(["CHANGELOG.md", "trunk"] => RECORDED))
    run_untagged

    assert_includes summary, "GitHub has published v0.4.0, and its record is finished.\n"
  end
end
