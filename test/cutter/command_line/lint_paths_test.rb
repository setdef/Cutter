# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "support/lint_test_case"

class LintPathsTest < LintTestCase
  def test_reads_the_settings_at_the_root_of_the_repository_from_a_folder_in_it
    add(SETTINGS => "title: 3\n", "gems/invoice/invoice.gemspec" => "")

    assert_equal ".config/cutter.yml:1:1: title is not a string\n1 problem in 1 file.\n", lint_in("gems/invoice")[1]
  end

  def test_checks_the_changelogs_from_the_root_of_the_repository
    add("ci/cutter.yml" => "changelog: docs/CHANGELOG.md\n", "docs/CHANGELOG.md" => CHANGELOG)

    assert_equal "No problems in cutter.yml, docs/CHANGELOG.md.\n", lint_in("ci", "cutter.yml")[1]
  end

  def test_refuses_to_answer_outside_a_git_repository
    Dir.mktmpdir do |folder|
      # A `.git` that isn't a repository stops git's search there, whatever
      # folder holds the temporary one.
      File.write(File.join(folder, ".git"), "")

      assert_equal [2, "", "cutter: no git repository at #{folder}; run cutter lint in one, or name one with " \
                           "-C DIR\n"], cutter("lint", "-C", folder)
    end
  end

  def test_refuses_a_folder_that_doesnt_exist
    assert_equal 2, cutter("lint", "-C", File.join(Dir.tmpdir, "cutter-no-such-folder")).first
  end

  def test_reports_a_changelog_through_a_symbolic_link
    add(SETTINGS => "changelog: CHANGES.md\n")
    link("CHANGES.md", "CHANGELOG.md")

    assert_equal "CHANGES.md: is a symbolic link, or is in a folder that is one, and Cutter reads and writes no " \
                 "changelog through one\n1 problem in 1 file.\n", lint[1]
  end

  def test_reports_a_changelog_whose_name_has_a_backslash
    add(SETTINGS => "changelog: 'docs\\CHANGELOG.md'\n", "docs/CHANGELOG.md" => CHANGELOG)

    assert_equal "docs\\CHANGELOG.md: is not a file\n1 problem in 1 file.\n", lint[1]
  end
end
