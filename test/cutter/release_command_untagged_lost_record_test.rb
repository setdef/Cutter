# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class ReleaseCommandUntaggedLostRecordTest < VersionCommitTestCase
  LOST = "the artifact cutter-version, which says what this run's build was given, could not be downloaded, so " \
         "Cutter releases nothing from 4f2a9c1: run the release job again, or a later commit's run releases its changes"

  def test_writes_no_version_on_the_branch_when_the_record_was_not_downloaded
    behind(artifacts: ["cutter-version"])
    run_untagged({}, record: nil)

    assert_released_nothing_and_warns(LOST)
    assert_empty checkout.pushed
  end

  def test_writes_the_version_in_a_run_that_kept_no_record
    behind
    run_untagged({}, record: nil)

    assert_equal ["chore: write v0.4.0 into the version files"], written.map(&:first)
  end

  def test_writes_the_version_when_an_input_kept_the_record_from_being_downloaded
    behind(artifacts: ["cutter-version"])
    run_untagged({ "CUTTER_RELEASE_WITHOUT_TAG" => "false" }, record: nil)

    assert_equal ["chore: write v0.4.0 into the version files"], written.map(&:first)
  end
end
