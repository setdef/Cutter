# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitFlagsTest < InitTestCase
  ANSWERS = "pass --changelog PATH for one project, or --package PREFIX=CHANGELOG for each package"

  def initialize(name)
    super
    # Changelogs that cutter init would ask about.
    add("gems/invoice/CHANGELOG.md" => "# Changelog\n", "gems/receipt/CHANGELOG.md" => "# Changelog\n")
  end

  def test_writes_one_project_with_the_changelog_it_is_given
    assert_equal "#{SCHEMA}changelog: \"gems/invoice/CHANGELOG.md\"\n",
                 init("--changelog", "gems/invoice/CHANGELOG.md", "--no-input").last
  end

  def test_writes_each_package_it_is_given_in_order
    assert_equal "#{SCHEMA}packages:\n  - prefix: \"receipt/\"\n    changelog: \"gems/receipt/CHANGELOG.md\"\n  " \
                 "- prefix: \"invoice/\"\n    changelog: \"gems/invoice/CHANGELOG.md\"\n",
                 init("--package", "receipt/=gems/receipt/CHANGELOG.md", "--package=invoice/=gems/invoice/CHANGELOG.md")
                   .last
  end

  def test_asks_nothing_when_the_flags_answer
    answer("1\n")

    assert_equal "", init("--changelog", "CHANGELOG.md")[2]
  end

  def test_refuses_a_package_with_no_changelog
    assert_equal [2, "", "cutter: --package takes PREFIX=CHANGELOG, such as " \
                         "invoice/=gems/invoice/CHANGELOG.md, not invoice/\n", nil],
                 init("--package", "invoice/")
  end

  def test_refuses_one_project_and_packages_together
    assert_equal [2, "", "cutter: --changelog is for one project and --package for packages; #{ANSWERS}\n", nil],
                 init("--changelog", "CHANGELOG.md", "--package", "invoice/=gems/invoice/CHANGELOG.md")
  end

  def test_refuses_to_write_settings_the_workflows_could_not_use
    assert_equal [2, "", "cutter: can't write .config/cutter.yml: changelog is not a path from the repository's " \
                         "root with no empty part, and no part . or ..\n", nil],
                 init("--changelog", "../CHANGELOG.md")
  end

  def test_refuses_an_option_of_init_for_lint
    assert_equal [2, "", "cutter: lint takes no --workflow; run cutter help lint to see its options\n"],
                 cutter("lint", "--workflow", "x.yml")
  end

  def test_shows_the_options_of_init_in_its_help
    assert_includes cutter("init", "--help")[1], "--no-input"
  end

  def test_leaves_the_options_of_init_out_of_the_help_of_lint
    refute_includes cutter("lint", "--help")[1], "--no-input"
  end

  def test_lists_only_the_formats_init_writes_in_its_help
    assert_includes cutter("init", "--help")[1], "      --format FORMAT    Write the answer as text or json\n"
  end

  def test_lists_the_formats_lint_writes_in_its_help
    assert_includes cutter("lint", "--help")[1], "      --format FORMAT    Write the answer as text, json, or github\n"
  end

  def test_leaves_the_formats_of_a_command_out_of_the_help_of_cutter
    assert_includes cutter("--help")[1],
                    "      --format FORMAT    Write the answer in a format; a command's help lists its own\n"
  end
end
