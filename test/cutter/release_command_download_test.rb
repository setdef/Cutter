# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/release_command_test_case"

class ReleaseCommandDownloadTest < ReleaseCommandTestCase
  PARTIAL = { "invoice-0.4.0.gem" => "the first half of a gem" }.freeze

  def test_has_the_build_cop_run_the_job_again_for_a_download_that_failed_partway
    held(artifacts: ["release"])

    assert_equal [1, "github"], failed(PARTIAL)
  end

  def test_has_the_build_cop_run_the_job_again_for_a_download_that_brought_nothing
    held(artifacts: ["release"])

    assert_equal [1, "github"], failed({})
    assert_includes summary, "the artifact release could not be downloaded from this run"
  end

  def test_blames_the_commit_for_an_artifact_that_the_run_didnt_upload
    assert_equal [1, "commit"], failed({})
    assert_includes summary, "this run uploaded no artifact named release"
  end

  def test_asks_for_no_file_of_a_release_that_is_out_already
    held(artifacts: ["release"], releases: ["v0.3.2", "v0.4.0"])

    assert_equal [0, nil], failed(PARTIAL)
  end

  private

  def failed(files)
    status = ArtifactFolder.open(files) do |folder|
      release({ "CUTTER_ARTIFACT_PATH" => folder, "CUTTER_ARTIFACT_DOWNLOAD" => "failure" })
    end
    [status, outputs["failure"]]
  end
end
