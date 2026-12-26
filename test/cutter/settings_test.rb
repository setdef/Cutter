# frozen_string_literal: true

require "test_helper"
require "cutter/settings"

class SettingsTest < Minitest::Test
  SHA = "4f2a9c1#{'0' * 33}".freeze

  Contents = Struct.new(:text) do
    def file(_path, _commit) = text
  end

  RUN = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "GITHUB_SHA" => SHA,
          "CUTTER_CHANGELOG" => "docs/CHANGELOG.md", "CUTTER_PACKAGES" => "",
          "CUTTER_TITLE" => "Invoice", "CUTTER_RECORD_COMMAND" => "", "CUTTER_RELEASE_WITHOUT_TAG" => "true" }.freeze

  def initialize(name)
    super
    @text = nil
  end

  def test_reads_the_inputs_when_the_commit_has_no_file
    assert_instance_of Cutter::InputSettings, settings
  end

  def test_reads_the_file_when_it_holds_a_setting_of_the_release_and_version_workflows
    hold("title: Receipt\n")

    assert_equal [Cutter::FileSettings, "Receipt"], [settings.class, settings.title]
  end

  def test_reads_the_inputs_when_the_file_holds_only_the_build_cops_settings
    hold("build-cop:\n  days: 5\n")

    assert_equal [Cutter::InputSettings, "Invoice"], [settings.class, settings.title]
  end

  def test_reads_the_file_when_it_holds_the_build_cops_settings_and_others
    hold("title: Receipt\nbuild-cop:\n  days: 5\n")

    assert_equal [Cutter::FileSettings, "Receipt"], [settings.class, settings.title]
  end

  def test_stops_for_a_file_cutter_cant_use_even_when_it_holds_none_of_them
    hold("build-cop: 5\n")

    assert_instance_of Cutter::UnusableSettings, settings
  end

  private

  def hold(text) = @text = text

  def settings = Cutter::Settings.read(RUN, Contents.new(@text))
end
