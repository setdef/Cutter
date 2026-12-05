# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "cutter/input_settings"

class VersionFilesSettingsTest < Minitest::Test
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  README = { "path" => "README.md", "below" => "## Install", "before" => 'tag: "v', "after" => '"' }.freeze
  INPUTS = { "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "" }.freeze
  TEXT = %(VERSION = "0.3.2"\n## Install\ngem "invoice", tag: "v0.3.1"\n)

  def initialize(name)
    super
    @declared = Cutter::VersionFile.list([GEM])
    @settings = nil
  end

  def test_gives_the_project_the_files_the_settings_file_declares
    stated = files("version-files" => [GEM, README]).map { [it.path, it.stated(TEXT)] }

    assert_equal [["lib/invoice/version.rb", "0.3.2"], ["README.md", "0.3.1"]], stated
  end

  def test_gives_each_package_the_files_its_entry_declares
    packages = [{ "prefix" => "invoice/", "changelog" => "CHANGELOG.md", "version-files" => [GEM] },
                { "prefix" => "receipt/", "changelog" => "CHANGELOG.md" }]

    paths = Cutter::FileSettings.new("packages" => packages).packages.to_a.map { it.version_files.map(&:path) }

    assert_equal [["lib/invoice/version.rb"], []], paths
  end

  def test_writes_a_version_into_a_kinds_line
    file = files("version-files" => [GEM]).fetch(0)

    assert_equal %(VERSION = "0.4.0"\n), file.written(%(VERSION = "0.3.2"\n), "0.4.0")
  end

  def test_gives_the_inputs_project_the_files_the_settings_file_declares
    paths = inputs(INPUTS).packages.to_a.fetch(0).version_files.map(&:path)

    assert_equal ["lib/invoice/version.rb"], paths
  end

  def test_refuses_the_files_of_one_project_beside_a_packages_input
    assert_equal "the settings file's version-files are those of a repository of one project, and the packages " \
                 "input lists packages: give each package's version-files in the settings file's packages",
                 inputs(INPUTS.merge("CUTTER_PACKAGES" => "invoice/ CHANGELOG.md")).problem
  end

  private

  def files(values)
    @settings = Cutter::FileSettings.new(values)
    @settings.packages.to_a.fetch(0).version_files
  end

  def inputs(env) = Cutter::InputSettings.new(env, Cutter::Backports::DEFAULT, @declared)
end
