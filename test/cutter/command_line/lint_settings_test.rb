# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintSettingsTest < LintTestCase
  def test_passes_settings_and_a_changelog_the_workflows_can_use
    add(SETTINGS => "title: Invoice\n")

    assert_equal [0, "No problems in .config/cutter.yml, CHANGELOG.md.\n", ""], lint
  end

  def test_reports_a_setting_in_the_words_of_the_workflows_check
    add(SETTINGS => "title: 3\n")

    assert_equal [1, ".config/cutter.yml:1:1: title is not a string\n1 problem in 1 file.\n", ""], lint
  end

  def test_reports_settings_that_are_not_yaml_in_libyamls_words
    add(SETTINGS => "title: [Invoice\n")

    assert_match(%r{\A\.config/cutter\.yml:1:8: it is not YAML: did not find expected ',' or '\]'}, lint[1])
  end

  def test_reports_a_key_that_is_no_setting
    add(SETTINGS => "titel: Invoice\n")

    assert_equal ".config/cutter.yml:1:1: titel is not a setting of Cutter's\n1 problem in 1 file.\n", lint[1]
  end

  def test_checks_no_changelog_for_settings_it_cant_use
    add(SETTINGS => "changelog: 3\n")

    assert_equal ".config/cutter.yml:1:1: changelog is not a string\n1 problem in 1 file.\n", lint[1]
  end
end
