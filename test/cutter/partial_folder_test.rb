# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/artifact_download"
require "cutter/built_files"

class PartialFolderTest < Minitest::Test
  PARTIAL = { "invoice-0.4.0.gem" => "half" }.freeze

  def self.folder(outcome, files)
    ArtifactFolder.open(files) do |path|
      env = { "CUTTER_ARTIFACT" => "gems", "CUTTER_ARTIFACT_PATH" => path, "CUTTER_ARTIFACT_DOWNLOAD" => outcome }
      yield Cutter::ArtifactDownload.new(env).folder
    end
  end

  def self.built(outcome, files)
    folder(outcome, files) { Cutter::BuiltFiles.new("gems", it, ".gem").of("") { |path| path } }
  end

  def test_gives_no_file_of_a_download_that_failed_partway
    stopped = assert_raises(Cutter::Unpublishable) { self.class.built("failure", PARTIAL) }

    assert_equal "the artifact gems could not be downloaded from this run", stopped.message
  end

  def test_gives_no_paths_of_one_either
    assert_raises(Cutter::Unpublishable) { self.class.folder("failure", PARTIAL, &:paths) }
  end

  def test_gives_the_files_of_a_download_that_didnt_fail
    assert_equal ["invoice-0.4.0.gem"], self.class.folder("skipped", PARTIAL, &:paths)
  end

  def test_reads_a_failed_download_that_left_no_file_as_an_empty_artifact
    assert_empty self.class.built("failure", {})
  end
end
