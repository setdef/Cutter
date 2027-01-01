# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/release_command_test_case"

class ReleaseCommandTest < ReleaseCommandTestCase
  def test_tags_the_commit_that_prepare_made_and_publishes_its_release
    assert_equal 0, release
    assert_equal [[["v0.4.0", PREPARED]], [["v0.4.0", "invoice 0.4.0"]]],
                 [created, github.published.map { [it.tag, it.title] }]
  end

  def test_releases_nothing_when_prepare_made_no_commit
    assert_equal 0, release({}, note: nil)
    assert_nothing_out("Nothing to release")
  end

  def test_releases_nothing_when_another_job_failed
    held(jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last])

    assert_equal 0, release
    assert_nothing_out("test did not pass in this run, so v0.4.0 is not released")
  end

  def test_releases_nothing_once_somebody_reverts_cutters_commit
    held(trunk: [RELEASED, PREPARED, LATER], messages: { LATER => "revert: x\n\nThis reverts commit #{PREPARED}." })

    assert_equal 0, release
    assert_nothing_out("d00d1e5 reverts Cutter's commit")
  end

  def test_publishes_nothing_of_a_download_that_failed_partway
    held(artifacts: ["release"])
    ArtifactFolder.open({ "invoice-0.4.0.gem" => "the first half of a gem" }) do |folder|
      release({ "CUTTER_ARTIFACT_PATH" => folder, "CUTTER_ARTIFACT_DOWNLOAD" => "failure" })
    end

    assert_nothing_out("the artifact release could not be downloaded from this run")
  end

  def test_fails_when_the_run_built_no_files
    # A build that makes nothing is the commit's fault, which the build cop
    # settles.
    assert_equal 1, release({ "CUTTER_ARTIFACT_PATH" => "/nowhere" })
    assert_nothing_out("this run uploaded no artifact named release")
  end
end
