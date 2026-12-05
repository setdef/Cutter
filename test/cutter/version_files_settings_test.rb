# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "cutter/version"
require "support/fake_github"

class VersionFilesSettingsTest < Minitest::Test
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  README = { "path" => "README.md", "below" => "## Install", "before" => 'tag: "v', "after" => '"' }.freeze
  TEXT = %(VERSION = "0.3.2"\n## Install\ngem "invoice", tag: "v0.3.1"\n)
  COMMIT = "4f2a9c1"
  # The project released 0.3.2 before the commit.
  RELEASED = Data.define(:previous_version).new(Cutter::Version.parse("0.3.2"))

  def initialize(name)
    super
    @settings = nil
    # The commit holds a version file of a kind Cutter ships, which states
    # the release before.
    @github = FakeGitHub.new(files: { ["lib/invoice/version.rb", COMMIT] => TEXT })
  end

  def test_gives_the_project_the_files_the_settings_file_declares
    stated = files("version-files" => [GEM, README]).map { [it.path, it.stated(TEXT)] }

    assert_equal [["lib/invoice/version.rb", "0.3.2"], ["README.md", "0.3.1"]], stated
  end

  def test_gives_each_package_the_files_its_entry_declares_or_finds_them
    packages = [{ "prefix" => "invoice/", "changelog" => "CHANGELOG.md", "version-files" => [GEM] },
                { "prefix" => "receipt/", "changelog" => "CHANGELOG.md" }]

    paths = Cutter::FileSettings.new("packages" => packages).packages.to_a.map { paths(it) }

    assert_equal [["lib/invoice/version.rb"], ["lib/invoice/version.rb"]], paths
  end

  def test_finds_no_file_for_a_project_that_declares_none_in_an_empty_list
    assert_empty files("version-files" => [], "title" => "Invoice")
  end

  def test_finds_the_files_of_a_project_that_declares_none
    assert_equal ["lib/invoice/version.rb"], files("title" => "Invoice").map(&:path)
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

  def files_of(project) = project.version_files.at(@github, COMMIT, RELEASED).files

  def paths(project) = files_of(project).map(&:path)
end
