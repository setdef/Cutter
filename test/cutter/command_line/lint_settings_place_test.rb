# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintSettingsPlaceTest < LintTestCase
  def test_gives_the_key_of_a_value_that_is_wrong
    add(SETTINGS => "# Invoice\ntitle: 3\n")

    assert_equal ".config/cutter.yml:2:1: title is not a string", lint[1].lines.first.chomp
  end

  def test_gives_the_key_inside_an_item_of_a_list
    add(SETTINGS => "packages:\n  - prefix: 3\n    changelog: CHANGELOG.md\n")

    assert_match(%r{\A\.config/cutter\.yml:2:5: packages\[0\]\.prefix is not a string}, lint[1])
  end

  def test_gives_the_item_that_is_wrong_as_a_whole
    add(SETTINGS => "packages:\n  - 3\n")

    assert_match(%r{\A\.config/cutter\.yml:2:5: packages\[0\] is not a mapping}, lint[1])
  end

  def test_gives_the_place_of_a_syntax_error_that_psych_gives
    add(SETTINGS => "title: x\n b: 2\n")

    assert_match(%r{\A\.config/cutter\.yml:2:3: it is not YAML: .* at line 2 column 3\n}, lint[1])
  end

  def test_gives_no_place_for_a_problem_about_the_whole_file
    add(SETTINGS => "[]\n")

    assert_equal ".config/cutter.yml: it is not a mapping", lint[1].lines.first.chomp
  end

  def test_gives_the_place_of_settings_from_standard_input
    pipe("title: 3\n")

    assert_equal "(standard input):1:1: title is not a string", lint("--config", "-")[1].lines.first.chomp
  end
end
