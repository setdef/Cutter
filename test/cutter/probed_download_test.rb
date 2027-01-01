# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/artifact_download"

class ProbedDownloadTest < Minitest::Test
  # What the download by name left in `arrived`, and the probe in `probed`.
  NOTHING = {}.freeze
  ARRIVED = { "arrived/invoice-0.4.0.tgz" => "half" }.freeze
  PROBED = { "probed/invoice-0.4.0.tgz" => "whole" }.freeze

  def self.paths(files, outcome = "success")
    ArtifactFolder.open(files) do |root|
      env = { "CUTTER_ARTIFACT" => "npm", "CUTTER_ARTIFACT_DOWNLOAD" => "failure",
              "CUTTER_ARTIFACT_PATH" => File.join(root, "arrived"), "CUTTER_ARTIFACT_PROBE" => outcome,
              "CUTTER_ARTIFACT_PROBE_PATH" => File.join(root, "probed") }
      Cutter::ArtifactDownload.new(env).folder.paths
    end
  end

  def test_reads_the_folder_of_an_artifact_that_the_run_didnt_upload
    assert_empty self.class.paths(NOTHING)
  end

  def test_takes_a_probe_that_failed_for_a_failed_download
    assert_raises(Cutter::Unpublishable) { self.class.paths(NOTHING, "failure") }
  end

  def test_takes_a_probe_that_brought_files_for_a_failed_download
    assert_raises(Cutter::Unpublishable) { self.class.paths(PROBED) }
  end

  def test_publishes_nothing_that_arrived_whatever_the_probe_found
    # The pattern of a name such as npm[x] matches nothing.
    assert_raises(Cutter::Unpublishable) { self.class.paths(ARRIVED) }
  end
end
