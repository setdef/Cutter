# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/pin"

class CommandLinePinTest < Minitest::Test
  COMMIT = "0123456789abcdef0123456789abcdef01234567"

  def test_points_editors_at_the_schema_at_the_commit
    assert_equal "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/#{COMMIT}/schema/" \
                 "cutter.schema.json",
                 Cutter::CommandLine::Pin.new(COMMIT, "v0.9.0").schema
  end

  def test_points_editors_nowhere_without_a_commit
    assert_nil Cutter::CommandLine::Pin.new(nil, "unreleased").schema
  end
end
