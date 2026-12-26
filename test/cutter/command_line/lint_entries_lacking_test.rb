# frozen_string_literal: true

require "test_helper"
require "support/lint_entries_test_case"

class LintEntriesLackingTest < LintEntriesTestCase
  LEAD = ".config/cutter.yml:5:5: version-files[0], whose paths are gems/*/needs.yml, covers no place that states "
  TEXTS = 'Cutter looks for a version after "{package}: \"" and before "\""'

  def test_reports_an_entry_that_covers_no_version_of_any_package_once
    assert_uncovered(%(tax: "0.3.2"\n), "a version of any package")
  end

  def test_reports_an_entry_whose_every_place_states_an_old_version
    assert_uncovered(%(invoice: "0.3.0"\n), "a version Cutter changes")
  end

  def test_counts_every_version_in_a_clone_with_no_tags
    hold(NEEDS => %(invoice: "0.3.0"\n))
    @tags = []

    assert_equal [0, ""], lint("-q")
  end

  def test_reports_a_file_a_project_lists_that_lacks_its_line
    hold(".config/cutter.yml" => "version-files:\n  - {path: README.md, before: v, after: \"\"}\n  " \
                                 "- {path: VERSION, before: \"\", after: \"\"}\n", "README.md" => "Invoice\n")

    assert_equal [1, ".config/cutter.yml:2:5: README.md has no line its declaration describes: Cutter looks for " \
                     "a version after \"v\" and at the end of a line\n.config/cutter.yml:3:5: VERSION is not a " \
                     "file: Cutter looks for a version at the start of a line and at the end of a line\n"], lint("-q")
  end

  private

  def assert_uncovered(pins, states)
    hold(NEEDS => pins)

    assert_equal [1, "#{LEAD}#{states}: #{TEXTS}\n"], lint("-q")
  end
end
