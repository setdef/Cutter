# frozen_string_literal: true

require "test_helper"
require "support/child_ruby"

class CutterExecutableTest < Minitest::Test
  EXE = File.expand_path("../../exe/cutter", __dir__)

  def test_shows_its_help_with_the_standard_library_alone
    out, err, status = ChildRuby.capture({}, EXE, "--help", stdin_data: "")

    assert_equal ["", 0], [err, status.exitstatus]
    assert_includes out, "Usage:\n"
  end

  def test_suggests_a_command_with_the_standard_library_alone
    _, err, status = ChildRuby.capture({}, EXE, "hlep", stdin_data: "")

    assert_equal ["cutter: unknown command hlep; did you mean help?\n", 2], [err, status.exitstatus]
  end
end
