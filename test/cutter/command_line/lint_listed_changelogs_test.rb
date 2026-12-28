# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintListedChangelogsTest < LintTestCase
  def test_checks_the_changelog_the_settings_name
    add(SETTINGS => "changelog: docs/CHANGES.md\n")

    assert_equal [1, "docs/CHANGES.md: does not exist\n1 problem in 1 file.\n", ""], lint
  end

  def test_checks_the_changelog_of_each_package
    add(SETTINGS => PACKAGES, "gems/invoice/CHANGELOG.md" => CHANGELOG)

    assert_equal "gems/receipt/CHANGELOG.md: does not exist\n1 problem in 1 file.\n", lint[1]
  end

  def test_names_each_file_it_passes
    add(SETTINGS => PACKAGES, "gems/invoice/CHANGELOG.md" => CHANGELOG, "gems/receipt/CHANGELOG.md" => CHANGELOG)

    assert_equal "No problems in .config/cutter.yml, gems/invoice/CHANGELOG.md, gems/receipt/CHANGELOG.md.\n",
                 lint[1]
  end

  def test_checks_the_default_changelog_without_settings
    assert_equal [0, "No problems in CHANGELOG.md.\n", ""], lint
  end

  def test_reports_a_missing_default_changelog_without_settings
    remove("CHANGELOG.md")

    assert_equal [1, "CHANGELOG.md: does not exist\n1 problem in 1 file.\n", ""], lint
  end

  def test_checks_the_default_changelog_for_settings_of_the_build_cop_alone
    add(SETTINGS => "per-push-workflow: x.yml\n")
    remove("CHANGELOG.md")

    assert_equal "CHANGELOG.md: does not exist\n1 problem in 1 file.\n", lint[1]
  end
end
