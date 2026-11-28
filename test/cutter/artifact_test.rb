# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/artifact"

class ArtifactTest < Minitest::Test
  def initialize(name)
    super
    @name = "release"
  end

  GEMS = { "invoice-0.4.0.gem" => "", "linux/invoice-0.4.0-x86_64-linux.gem" => "", ".notes" => "" }.freeze

  def test_publishes_each_file_under_its_name_from_any_folder_in_name_order
    ArtifactFolder.open(GEMS) do |folder|
      assert_equal %w[.notes invoice-0.4.0-x86_64-linux.gem invoice-0.4.0.gem],
                   Cutter::Artifact.new("release", folder).assets.keys
    end
  end

  def test_gives_each_files_path_in_the_folder
    ArtifactFolder.open(GEMS) do |folder|
      assert_equal File.join(folder, "linux", "invoice-0.4.0-x86_64-linux.gem"),
                   Cutter::Artifact.new("release", folder).assets["invoice-0.4.0-x86_64-linux.gem"]
    end
  end

  def test_passes_an_artifact_of_files_with_names_of_their_own
    assert_nil problem(GEMS)
  end

  def test_stops_when_the_folder_is_missing
    ArtifactFolder.open({}) do |folder|
      assert_equal "this run uploaded no artifact named release",
                   Cutter::Artifact.new("release", File.join(folder, "missing")).problem
    end
  end

  def test_stops_when_the_artifact_holds_only_folders
    ArtifactFolder.open({}) do |folder|
      Dir.mkdir(File.join(folder, "linux"))

      assert_equal "this run uploaded no artifact named dist", Cutter::Artifact.new("dist", folder).problem
    end
  end

  def test_stops_on_two_files_with_one_name
    assert_equal "the artifact release holds two or more files named invoice.gem: " \
                 "linux/invoice.gem, windows/invoice.gem; give each file a name of its own",
                 problem("linux/invoice.gem" => "", "windows/invoice.gem" => "")
  end

  def test_stops_on_a_file_named_sha256sums
    assert_equal "the artifact release holds checks/SHA256SUMS; leave it out, since Cutter writes SHA256SUMS",
                 problem("invoice.gem" => "", "checks/SHA256SUMS" => "")
  end

  private

  def problem(files) = ArtifactFolder.open(files) { |folder| Cutter::Artifact.new(@name, folder).problem }
end
