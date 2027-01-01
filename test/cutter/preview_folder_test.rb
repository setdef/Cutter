# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/artifact_download"

class PreviewFolderTest < Minitest::Test
  PARTIAL = { "invoice-0.4.0.gem" => "half" }.freeze
  FAILED = "the artifact gems could not be downloaded from this run"

  def self.paths(outcome, files)
    ArtifactFolder.open(files) do |path|
      env = { "CUTTER_ARTIFACT" => "gems", "CUTTER_ARTIFACT_PATH" => path, "CUTTER_ARTIFACT_DOWNLOAD" => outcome }
      Cutter::ArtifactDownload.new(env).preview_folder.paths
    end
  end

  def test_gives_both_causes_when_a_failed_download_left_no_file
    assert_refuses("#{FAILED}, or this run didn't upload it", {})
  end

  def test_gives_the_failed_download_when_files_arrived
    assert_refuses(FAILED, PARTIAL)
  end

  def test_gives_the_files_of_a_download_that_didnt_fail
    assert_equal ["invoice-0.4.0.gem"], self.class.paths("success", PARTIAL)
  end

  private

  def assert_refuses(problem, files)
    stopped = assert_raises(Cutter::Unpublishable) { self.class.paths("failure", files) }

    assert_equal problem, stopped.message
  end
end
