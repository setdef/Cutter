# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/settings_sources"

class SettingsSourcesTest < Minitest::Test
  def test_has_no_text_for_no_settings_file
    assert_equal "", Cutter::CommandLine::SettingsSources::None.new.text
  end
end
