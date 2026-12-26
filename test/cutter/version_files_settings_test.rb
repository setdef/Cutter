# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "support/fake_github"

class VersionFilesSettingsTest < Minitest::Test
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  README = { "path" => "README.md", "below" => "## Install", "before" => 'tag: "v', "after" => '"' }.freeze
  TEXT = %(VERSION = "0.3.2"\n## Install\ngem "invoice", tag: "v0.3.1"\n)
  # The project has no release before the commit, so Cutter finds nothing.
  NO_RELEASE = Data.define(:commit, :previous).new("4f2a9c1", nil)

  def initialize(name)
    super
    @settings = nil
    @github = FakeGitHub.new
  end

  def test_gives_the_project_the_files_the_settings_file_declares
    stated = files("version-files" => [GEM, README]).map { [it.path, it.stated(TEXT)] }

    assert_equal [["lib/invoice/version.rb", "0.3.2"], ["README.md", "0.3.1"]], stated
  end

  def test_gives_each_package_the_files_its_entry_declares
    packages = [{ "prefix" => "invoice/", "changelog" => "CHANGELOG.md", "version-files" => [GEM] },
                { "prefix" => "receipt/", "changelog" => "CHANGELOG.md" }]

    paths = Cutter::FileSettings.new("packages" => packages).packages.to_a.map { paths(it) }

    assert_equal [["lib/invoice/version.rb"], []], paths
  end

  def test_tells_an_empty_list_from_no_list
    listed, unlisted = [{ "version-files" => [] }, {}].map { Cutter::DeclaredFiles.of(it, Cutter::KeyPath.new) }

    assert_instance_of Cutter::DeclaredFiles, listed
    assert_equal Cutter::UndeclaredFiles, unlisted
  end

  def test_gives_no_file_for_an_empty_list
    assert_empty files("version-files" => [])
  end

  def test_writes_a_version_into_a_kinds_line
    file = files("version-files" => [GEM]).fetch(0)

    assert_equal %(VERSION = "0.4.0"\n), file.written(%(VERSION = "0.3.2"\n), "0.4.0")
  end

  private

  def files(values)
    @settings = Cutter::FileSettings.new(values)
    files_of(@settings.packages.to_a.fetch(0))
  end

  def files_of(project) = project.files_at(@github, NO_RELEASE, Cutter::TargetVersions.new(nil)).files

  def paths(project) = files_of(project).map(&:path)
end
