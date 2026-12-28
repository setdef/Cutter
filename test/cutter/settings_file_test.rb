# frozen_string_literal: true

require "test_helper"
require "cutter/settings_file"

class SettingsFileTest < Minitest::Test
  SHA = "4f2a9c1#{'0' * 33}".freeze

  def initialize(name)
    super
    @text = ""
  end

  def test_gives_the_settings_of_a_file_cutter_can_use
    read("changelog: a.md\n")

    assert_equal [Cutter::FileSettings, ["a.md"]], [settings.class, settings.packages.to_a.map(&:changelog)]
  end

  def test_says_why_cutter_cant_use_a_file_and_names_it_at_the_commit
    read("changelog: 1\n")

    assert_equal "Cutter can't use .config/cutter.yml at 4f2a9c1: changelog is not a string", settings.problem
  end

  def test_gives_no_setting_for_a_file_cutter_cant_use
    read("changelog: 1\n")

    given = settings.class

    assert_equal [Cutter::UnusableSettings, %i[column line path problem within]],
                 [given, given.public_instance_methods(false).sort]
  end

  def test_keeps_the_path_of_the_key_with_the_problem
    read("packages:\n  - prefix: 3\n    changelog: CHANGELOG.md\n")

    assert_equal ["packages", 0, "prefix"], settings.path.steps
  end

  def test_keeps_the_line_and_column_of_a_syntax_error
    read("trunk: x\n b: 2\n")

    assert_equal [2, 3], [settings.line, settings.column]
  end

  def test_says_why_cutter_cant_load_a_file
    read("")

    assert_equal "Cutter can't use .config/cutter.yml at 4f2a9c1: it is not a mapping", settings.problem
  end

  private

  def read(text) = @text = text

  def settings = Cutter::SettingsFile.new(@text, "at #{SHA[0, 7]}").settings
end
