# frozen_string_literal: true

require "test_helper"
require "cutter/input_settings"

class VersionFromInputSettingsTest < Minitest::Test
  INPUTS = { "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "invoice/ CHANGELOG.md" }.freeze
  PIN = { "path" => "runtime/sources.yml", "below" => "ruby:", "before" => "  version: ", "after" => "" }.freeze

  def test_refuses_a_declared_line_beside_a_packages_input
    settings = Cutter::InputSettings.new(INPUTS, Cutter::FileOnlySettings.new({ "version-from" => PIN }))

    assert_equal "the settings file's version-from declares the version of a repository of one project, and the " \
                 "packages input lists packages: leave version-from out, and let each package's changelog call for " \
                 "its versions", settings.problem
  end

  def test_gives_the_inputs_project_the_declared_line
    settings = Cutter::InputSettings.new(INPUTS.merge("CUTTER_PACKAGES" => ""),
                                         Cutter::FileOnlySettings.new({ "version-from" => PIN }))

    assert_equal [nil, Cutter::DeclaredProject], [settings.problem, settings.packages.to_a.fetch(0).class]
  end
end
