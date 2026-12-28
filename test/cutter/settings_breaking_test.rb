# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "cutter/settings_check"

class SettingsBreakingTest < Minitest::Test
  def self.version(name, values) = Cutter::FileSettings.new(values).packages.of_tag(name).tag(name).version

  def test_reads_tags_of_pre_releases_with_pre_release
    assert_equal Cutter::Version.parse("2.0.0-beta.1"),
                 SettingsBreakingTest.version("v2.0.0-beta.1", { "breaking" => "pre-release" })
  end

  def test_reads_no_tag_of_a_pre_release_by_default
    assert_nil SettingsBreakingTest.version("v2.0.0-beta.1", {})
  end

  def test_refuses_another_value
    assert_equal "breaking is not auto-release or pre-release",
                 Cutter::SettingsCheck.problem({ "breaking" => "prerelease" }).to_s
  end
end
