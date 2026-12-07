# frozen_string_literal: true

require "test_helper"
require "cutter/input_settings"
require "support/fake_github"

class VersionFilesInputSettingsTest < Minitest::Test
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  INPUTS = { "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "" }.freeze
  # The project has no release before the commit, so Cutter finds nothing.
  NO_RELEASE = Data.define(:commit, :previous_version).new("4f2a9c1", nil)

  def initialize(name)
    super
    @declared = Cutter::DeclaredFiles.new(Cutter::VersionFile.list([GEM]))
    @github = FakeGitHub.new
  end

  def test_gives_the_inputs_project_the_files_the_settings_file_declares
    paths = paths(inputs(INPUTS).packages.to_a.fetch(0))

    assert_equal ["lib/invoice/version.rb"], paths
  end

  def test_refuses_the_files_of_one_project_beside_a_packages_input
    assert_equal "the settings file's version-files are those of a repository of one project, and the packages " \
                 "input lists packages: give each package's version-files in the settings file's packages",
                 inputs(INPUTS.merge("CUTTER_PACKAGES" => "invoice/ CHANGELOG.md")).problem
  end

  def test_takes_an_empty_list_beside_a_packages_input
    settings = Cutter::InputSettings.new(INPUTS.merge("CUTTER_PACKAGES" => "invoice/ CHANGELOG.md"),
                                         Cutter::Backports::DEFAULT, Cutter::DeclaredFiles.new([]))

    assert_nil settings.problem
  end

  private

  def paths(project) = project.files_at(@github, NO_RELEASE).files.map(&:path)

  def inputs(env) = Cutter::InputSettings.new(env, Cutter::Backports::DEFAULT, @declared)
end
