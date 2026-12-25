# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedPushedTest < UntaggedTestCase
  # acme/invoice once a person pushed v1.0.0 on trunk's commit 4f2a9c1, and
  # the run for that tag published it, with no record on trunk yet.
  PUSHED = InvoiceRepository::UNRECORDED.merge(tags: { "v0.3.2" => InvoiceRepository::RELEASED, "v1.0.0" => SHA },
                                               releases: %w[v0.3.2 v1.0.0]).freeze
  FINISHED = "GitHub has published v1.0.0, and its record is finished.\n"

  def test_goes_on_to_record_a_published_tag_a_person_pushed_on_the_commit
    held(**PUSHED)
    run_untagged({}, record: { tags: ["v1.0.0"] })

    assert_equal [[], "", "tag=v1.0.0\n", "record-tag=v1.0.0\n"],
                 [github.published, annotations, *outputs.lines.values_at(2, 3)]
  end

  def test_goes_on_to_record_a_published_tag_whatever_version_this_runs_build_carries
    held(**PUSHED)
    run_untagged

    assert_equal ["", "record-tag=v1.0.0\n"], [annotations, outputs.lines.fetch(3)]
  end

  def test_says_a_published_and_recorded_tag_is_finished_whatever_version_this_runs_build_carries
    recorded
    run_untagged

    assert_equal "", annotations
    assert_includes summary, FINISHED
  end

  def test_says_a_published_and_recorded_tag_is_finished_when_a_later_commit_has_released
    later = "5b0c1d2#{'0' * 33}"
    recorded(trunk: [*HELD.fetch(:trunk), later], tags: PUSHED.fetch(:tags).merge("v1.1.0" => later),
             releases: %w[v0.3.2 v1.0.0 v1.1.0])
    run_untagged

    assert_equal "", annotations
    assert_includes summary, FINISHED
  end

  private

  def recorded(**state)
    trunk = InvoiceChangelog::RECORDED.sub("[0.4.0]", "[1.0.0]")
    held(**PUSHED, stable: SHA, files: PUSHED.fetch(:files).merge(["CHANGELOG.md", "trunk"] => trunk), **state)
  end
end
