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
    read("title: Invoice\n")

    assert_equal [nil, "Invoice"], [settings.problem, settings.title]
  end

  def test_says_why_cutter_cant_use_a_file_and_names_it_at_the_commit
    read("title: 1\n")

    assert_equal "Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string", settings.problem
  end

  def test_says_why_cutter_cant_load_a_file
    read("")

    assert_equal "Cutter can't use .config/cutter.yml at 4f2a9c1: it holds no YAML document", settings.problem
  end

  private

  def read(text) = @text = text

  def settings = Cutter::SettingsFile.new(@text, SHA).settings
end
