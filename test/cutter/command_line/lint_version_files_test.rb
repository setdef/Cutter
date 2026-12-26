# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintVersionFilesTest < LintTestCase
  DECLARED = "version-files:\n  - {path: README.md, below: \"## Install\", before: 'tag: \"v', after: '\"'}\n  " \
             "- {path: VERSION, before: \"\", after: \"\"}\n"
  README = "## Install\n\ntag: \"v0.4.0\"\n"
  PLACE = ".config/cutter.yml:2:5: "
  LINE = 'Cutter looks for a version after "tag: \"v" and before "\"", below a line that starts with "## Install"'
  ALONE = "Cutter looks for a version at the start of a line and at the end of a line"

  def test_passes_files_that_state_their_lines
    declare("README.md" => README, "VERSION" => "0.4.0\n")

    assert_equal 0, lint.first
  end

  def test_passes_a_version_higher_than_the_last_release
    declare("README.md" => README, "VERSION" => "9.0.0\n")

    assert_equal 0, lint.first
  end

  def test_reports_a_line_that_is_gone_at_its_declaration_with_the_texts_it_looked_for
    declare("README.md" => "## Install\n\nWith a tag.\n", "VERSION" => "0.4.0\n")

    assert_equal [1, "#{PLACE}README.md has no line its declaration describes: #{LINE}\n"], problems
  end

  def test_reports_a_file_that_is_not_there
    declare("README.md" => README)

    assert_equal [1, ".config/cutter.yml:3:5: VERSION is not a file: #{ALONE}\n"], problems
  end

  def test_reports_a_symbolic_link
    declare("README.md" => README, "number" => "0.4.0\n")
    link("VERSION", "number")

    assert_equal [1, ".config/cutter.yml:3:5: VERSION is not a file: #{ALONE}\n"], problems
  end

  def test_reports_a_version_cutter_cannot_read_in_the_words_of_a_run
    declare("README.md" => README, "VERSION" => "1.02.0\n")

    assert_equal [1, ".config/cutter.yml:3:5: VERSION states 1.02.0, and Cutter reads a version only as three " \
                     "numbers, none with a leading zero, or as a pre-release of the form it makes, in the file's " \
                     "spelling: #{ALONE}\n"], problems
  end

  def test_reports_each_packages_declaration_at_its_own_place
    add(SETTINGS => "packages:\n  - {prefix: invoice/, changelog: CHANGELOG.md}\n  " \
                    "- prefix: receipt/\n    changelog: CHANGELOG.md\n    " \
                    "version-files:\n      - {path: version.rb, kind: version.rb}\n")

    assert_equal [1, ".config/cutter.yml:6:9: version.rb is not a file: Cutter looks for a version after " \
                     "\"VERSION = \\\"\" and before \"\\\"\"\n"], problems
  end

  def test_passes_a_project_that_declares_an_empty_list
    add(SETTINGS => "version-files: []\n")

    assert_equal 0, lint("--places").first
  end

  private

  def declare(files) = add(files.merge(SETTINGS => DECLARED))

  def problems = lint("-q").take(2)
end
