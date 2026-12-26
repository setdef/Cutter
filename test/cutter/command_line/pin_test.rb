# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/pin"

class CommandLinePinTest < Minitest::Test
  def test_points_editors_at_the_schema_at_the_pin
    assert_equal "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/v0.9.0/schema/" \
                 "cutter.schema.json",
                 Cutter::CommandLine::Pin.new("v0.9.0").schema
  end

  def test_points_editors_nowhere_with_nothing_to_pin
    assert_nil Cutter::CommandLine::Pin.new(nil).schema
  end
end
