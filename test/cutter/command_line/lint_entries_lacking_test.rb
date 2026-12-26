# frozen_string_literal: true

require "test_helper"
require "support/lint_entries_test_case"

class LintEntriesLackingTest < LintEntriesTestCase
  LEAD = ".config/cutter.yml:5:5: version-files[0], whose paths are gems/*/needs.yml, covers no place that states "

  def test_reports_an_entry_that_covers_no_version_of_any_package_once
    hold(NEEDS => %(tax: "0.3.2"\n))

    assert_equal [1, "#{LEAD}a version of any package\n"], lint("-q")
  end

  def test_reports_an_entry_whose_every_place_states_an_old_version
    hold(NEEDS => %(invoice: "0.3.0"\n))

    assert_equal [1, "#{LEAD}a version Cutter changes\n"], lint("-q")
  end

  def test_counts_every_version_in_a_clone_with_no_tags
    hold(NEEDS => %(invoice: "0.3.0"\n))
    @tags = []

    assert_equal [0, ""], lint("-q")
  end

  def test_reports_a_file_a_project_lists_that_lacks_its_line
    hold(".config/cutter.yml" => "version-files:\n  - {path: README.md, before: v, after: \"\"}\n  " \
                                 "- {path: VERSION, before: \"\", after: \"\"}\n", "README.md" => "Invoice\n")

    assert_equal [1, ".config/cutter.yml:1:1: README.md has no line its declaration describes\n" \
                     ".config/cutter.yml:1:1: VERSION is not a file\n"], lint("-q")
  end
end
