# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class ReleaseCommandUntaggedBesideTest < VersionCommitTestCase
  # The run's commit states 0.3.2, and v0.4.0 is on WRITTEN, a version commit
  # of Cutter's whose parent the run's commit is.
  WRITTEN = "9c8b7a6#{'0' * 33}".freeze
  UNBUILT = "v0.4.0 points at 9c8b7a6, which this run didn't build, so it leaves the release to the run " \
            "that does: when that one stops, a later commit's run releases the changes"

  def test_goes_on_to_record_the_release_of_a_version_commit_on_the_runs_commit
    released(releases: %w[v0.3.2 v0.4.0])
    run_untagged

    assert_equal [[], [], "record-tag=v0.4.0\nrecord-commit=#{WRITTEN}\npublished=false\nrecord=true\n"],
                 [github.published, checkout.pushed, outputs.lines.drop(3).join]
  end

  def test_names_the_version_commit_as_the_one_that_released
    released(releases: %w[v0.3.2 v0.4.0])
    run_untagged

    assert_equal "commit=#{WRITTEN}\nversion=0.4.0\ntag=v0.4.0\n", outputs.lines.take(3).join
  end

  def test_leaves_a_version_commits_tag_with_no_release_to_the_run_that_built_it
    released

    run_untagged

    assert_released_nothing_and_notes(UNBUILT)
  end

  private

  def released(**state)
    behind(beside: { WRITTEN => SHA }, tags: { "v0.3.2" => InvoiceRepository::RELEASED, "v0.4.0" => WRITTEN }, **state)
  end
end
