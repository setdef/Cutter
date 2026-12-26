# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"
require "support/largest_settings"

class InitLargeSettingsTest < InitTestCase
  def test_keeps_the_settings_at_the_end_of_the_largest_file_it_writes_over
    add(SETTINGS => LargestSettings.ending("tags-without-v: true\n"))

    assert_equal [0, "#{SCHEMA}tags-without-v: true\n"], init("--force").values_at(0, 3)
  end
end
