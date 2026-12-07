# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/fake_github"
require "cutter/artifact"
require "cutter/folder"

class ArtifactNamesTest < Minitest::Test
  class Listed < Cutter::Artifact
    def initialize(name, folder, github, listed)
      super(name, Cutter::Folder.new(folder), github)
      # One file under a name that some systems' files can't have, so that a
      # test of the name runs on every system.
      @listed = { listed => File.join(folder, "invoice.gem") }
    end

    def assets = @listed
  end

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  def test_stops_on_a_name_with_a_newline
    assert_equal "the artifact release holds a file whose name has a newline or a backslash: \"a\\nb.gem\"; " \
                 "rename it", problem("a\nb.gem")
  end

  def test_stops_on_a_name_with_a_backslash
    assert_equal "the artifact release holds a file whose name has a newline or a backslash: \"a\\\\b.gem\"; " \
                 "rename it", problem("a\\b.gem")
  end

  private

  def problem(name)
    ArtifactFolder.open("invoice.gem" => "") do |folder|
      Listed.new("release", folder, @github, name).problem
    end
  end
end
