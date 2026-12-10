# frozen_string_literal: true

require "test_helper"
require "cutter/file_only_settings"
require "cutter/settings_check"

class SettingsBreakingTest < Minitest::Test
  def test_reads_tags_of_pre_releases_with_pre_release
    form = Cutter::FileOnlySettings.new({ "breaking" => "pre-release" }).tag_form

    assert_equal Cutter::Version.parse("2.0.0-beta.1"), form.version("v2.0.0-beta.1", "")
  end

  def test_reads_no_tag_of_a_pre_release_by_default
    assert_nil Cutter::FileOnlySettings.new({}).tag_form.version("v2.0.0-beta.1", "")
  end

  def test_keeps_tags_without_the_v_beside_pre_release
    form = Cutter::FileOnlySettings.new({ "breaking" => "pre-release", "tags-without-v" => true }).tag_form

    assert_equal "invoice/", form.lead("invoice/")
  end

  def test_refuses_another_value
    assert_equal "breaking is not auto-release or pre-release",
                 Cutter::SettingsCheck.problem({ "breaking" => "prerelease" }).to_s
  end
end
