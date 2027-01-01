# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/release_command_tag_test_case"
require "support/release_outage"

class ReleaseCommandTagFailureTest < ReleaseCommandTagTestCase
  include ReleaseOutage

  def test_says_to_run_the_job_again_when_github_fails
    first
    outage(502)

    assert_equal 1, tagged
    refute_includes summary, "the build cop runs this job again"
    assert_includes summary, "502 to POST /repos/acme/invoice/releases; run the release job again"
  end

  def test_says_to_run_the_job_again_for_a_download_that_failed
    first(artifacts: ["release"])

    status = ArtifactFolder.open({}) do |folder|
      tagged({ "CUTTER_ARTIFACT_PATH" => folder, "CUTTER_ARTIFACT_DOWNLOAD" => "failure" })
    end

    assert_equal 1, status
    assert_includes summary, "the artifact release could not be downloaded from this run; run the release job again"
  end
end
