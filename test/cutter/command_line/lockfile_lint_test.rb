# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/lockfile_lint"
require "cutter/declared_files"
require "support/artifact_folder"

class LockfileLintTest < Minitest::Test
  Repository = Data.define(:files)
  DECLARED = { "version-files" => [{ "path" => "lib/invoice/version.rb", "kind" => "version.rb" }] }.freeze

  def test_leaves_out_a_tracked_lockfile_that_the_checkout_has_no_file_for
    files = Cutter::DeclaredFiles.of(DECLARED, Cutter::KeyPath.new).declared

    ArtifactFolder.open({}) do |root|
      lint = Cutter::CommandLine::LockfileLint.new(root, Repository.new(["Gemfile.lock"]))

      assert_empty lint.messages(files, files)
    end
  end
end
