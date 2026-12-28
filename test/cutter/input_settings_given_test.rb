# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "cutter/input_settings"

class InputSettingsGivenTest < Minitest::Test
  DEFAULTS = { "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "", "CUTTER_TITLE" => "",
               "CUTTER_RECORD_COMMAND" => "", "CUTTER_RELEASE_WITHOUT_TAG" => "true" }.freeze
  GIVEN = { "CUTTER_CHANGELOG" => "docs/CHANGELOG.md", "CUTTER_PACKAGES" => "invoice/ docs/CHANGELOG.md",
            "CUTTER_TITLE" => "Invoice", "CUTTER_RECORD_COMMAND" => "rake version",
            "CUTTER_RELEASE_WITHOUT_TAG" => "false" }.freeze

  def test_has_given_no_input_when_each_holds_its_default
    refute_predicate Cutter::InputSettings.new(DEFAULTS), :inputs_given?
  end

  GIVEN.each do |name, value|
    define_method("test_has_given_an_input_when_only_#{name.downcase}_differs_from_its_default") do
      assert_predicate Cutter::InputSettings.new(DEFAULTS.merge(name => value)), :inputs_given?
    end
  end

  def test_has_given_none_when_the_settings_come_from_a_file
    refute_predicate Cutter::FileSettings.new("title" => "Invoice"), :inputs_given?
  end
end
