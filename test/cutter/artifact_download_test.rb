# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/fake_github"
require "cutter/artifact"
require "cutter/folder"

class ArtifactDownloadTest < Minitest::Test
  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  def test_stops_when_the_folder_is_missing
    ArtifactFolder.open({}) do |folder|
      assert_equal "this run uploaded no artifact named release", problem(File.join(folder, "missing"))
    end
  end

  def test_stops_when_the_artifact_holds_only_folders
    ArtifactFolder.open({}) do |folder|
      Dir.mkdir(File.join(folder, "linux"))

      assert_equal "this run uploaded no artifact named release", problem(folder)
    end
  end

  def test_says_the_download_failed_when_the_run_uploaded_the_artifact
    @github = FakeGitHub.new(artifacts: ["release"])

    ArtifactFolder.open({}) do |folder|
      assert_equal "the artifact release could not be downloaded from this run; run the release job again",
                   problem(File.join(folder, "missing"))
    end
  end

  def test_asks_github_nothing_when_the_artifact_has_files
    ArtifactFolder.open("invoice.gem" => "") { |folder| problem(folder) }

    assert_empty @github.requests
  end

  private

  def problem(folder) = Cutter::Artifact.new("release", Cutter::Folder.new(folder), @github).problem
end
