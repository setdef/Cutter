# frozen_string_literal: true

require "test_helper"
require "cutter/settings_file"

class SettingsFilePlaceTest < Minitest::Test
  SHA = "4f2a9c1#{'0' * 33}".freeze

  def initialize(name)
    super
    @text = ""
  end

  def test_keeps_the_path_of_the_key_with_the_problem
    read("packages:\n  - prefix: 3\n    changelog: CHANGELOG.md\n")

    assert_equal ["packages", 0, "prefix"], settings.path.steps
  end

  def test_keeps_the_line_and_column_of_a_syntax_error
    read("trunk: x\n b: 2\n")

    assert_equal [2, 3], [settings.line, settings.column]
  end

  private

  def read(text) = @text = text

  def settings = Cutter::SettingsFile.new(@text, "at #{SHA[0, 7]}").settings
end
