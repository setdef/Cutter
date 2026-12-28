# frozen_string_literal: true

require "test_helper"
require "support/lint_entries_test_case"

class LintFaultsTest < LintEntriesTestCase
  VERSION = "lib/invoice/version.rb"

  def test_reports_no_problem_in_a_file_the_project_never_declared
    hold(".config/cutter.yml" => "trunk: Invoice\n", VERSION => %(VERSION = "0.3.2"\n))
    @tags = ["v0.3.2"]

    status, = lint("--places") { |root| File.write(File.join(root, VERSION), %(VERSION = "1.02.0"\n)) }

    assert_equal 0, status
  end

  def test_reports_a_version_it_cannot_read_in_a_line_that_every_package_shares
    hold(".config/cutter.yml" => shared("{path: '{package}.txt', before: v, after: \"\"}"),
         "invoice.txt" => "v1.02.0\n")

    status, out = lint("-q")

    assert_equal 1, status
    assert_match(%r{\A\.config/cutter\.yml:4:5: invoice\.txt states 1\.02\.0, }, out)
  end

  def test_reports_a_version_it_cannot_read_in_a_file_found_beside_the_entries_every_package_shares
    hold(".config/cutter.yml" => shared("{paths: gems/*/needs.yml, before: '{package}: ', after: \"\"}"),
         NEEDS => "invoice: 0.3.2\n", VERSION => %(VERSION = "0.3.2"\n))

    status, out = lint("-q") { |root| File.write(File.join(root, VERSION), %(VERSION = "1.02.0"\n)) }

    assert_equal 1, status
    assert_match(%r{\A\.config/cutter\.yml\S* lib/invoice/version\.rb states 1\.02\.0, }, out)
  end

  def test_reports_the_texts_of_a_kinds_lines_for_an_entry_that_every_package_shares
    hold(".config/cutter.yml" => shared("{path: '{package}.rb', kind: version.rb}"))

    status, out = lint("-q")

    assert_equal 1, status
    assert_match(/version of any package: Cutter looks for a version after "VERSION = \\"" and before "\\""\n/, out)
  end

  private

  def shared(entry) = "packages:\n  - {prefix: invoice/, changelog: CHANGELOG.md}\nversion-files:\n  - #{entry}\n"
end
