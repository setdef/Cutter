# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckTest < Minitest::Test
  PATH = "is not a path from the repository's root with no empty part, and no part . or .."

  def initialize(name)
    super
    # The file's top level, whose path messages name `it`.
    @top = Cutter::KeyPath.new
  end

  def test_reads_a_mapping_of_the_settings
    assert_nil problem({ "changelog" => "CHANGELOG.md", "packages" => [], "record-command" => "",
                         "title" => "Invoice", "release-without-tag" => false })
  end

  def test_refuses_a_file_that_is_no_mapping
    assert_equal "it is not a mapping", problem(["changelog"])
  end

  def test_names_a_key_that_is_no_setting
    assert_equal "branches is not a setting of Cutter's", problem({ "branches" => ["trunk"] })
  end

  def test_quotes_a_key_with_other_characters_than_letters_digits_dashes_and_underscores
    assert_equal "[\"::error::x\\n\"] is not a setting of Cutter's", problem({ "::error::x\n" => 1 })
  end

  def test_cuts_a_key_past_sixty_four_characters_quotes_it_and_marks_the_cut
    assert_equal ["[#{('a' * 64).dump}...] is not a setting of Cutter's",
                  "[#{("\n" * 64).dump}...] is not a setting of Cutter's"],
                 [problem({ "a" * 65 => 1 }), problem({ "\n" * 30_000 => 1 })]
  end

  def test_names_a_key_of_sixty_four_characters_whole
    key = "a" * 64

    assert_equal "#{key} is not a setting of Cutter's", problem({ key => 1 })
  end

  def test_refuses_a_key_that_is_no_string_without_echoing_it
    assert_equal "it has a key that is not a string", problem({ 1 => "x" })
  end

  def test_names_each_setting_of_the_wrong_type
    { "changelog" => "is not a string", "record-command" => "is not a string", "title" => "is not a string",
      "release-without-tag" => "is not true or false", "packages" => "is not a list" }.each do |key, words|
      assert_equal "#{key} #{words}", problem({ key => {} }), key
    end
  end

  def test_refuses_a_changelog_path_that_leaves_the_repositorys_contents
    ["", "../CHANGELOG.md", "docs//CHANGELOG.md", "/CHANGELOG.md"].each do |path|
      assert_equal "changelog #{PATH}", problem({ "changelog" => path }), path
    end
  end

  private

  def problem(document) = Cutter::SettingsCheck::SETTINGS.call(document, @top)&.to_s
end
