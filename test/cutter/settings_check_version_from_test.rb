# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckVersionFromTest < Minitest::Test
  PIN = { "path" => "runtime/sources.yml", "below" => "ruby:", "before" => "  version: ", "after" => "" }.freeze

  def test_reads_a_line_by_its_own_texts_or_by_a_kind
    assert_equal [nil, nil], [problem(PIN), problem({ "path" => "lib/rubies/version.rb", "kind" => "version.rb" })]
  end

  def test_names_what_a_declaration_lacks
    assert_equal "version-from has no kind, and no before and after", problem({ "path" => "VERSION" })
  end

  def test_refuses_a_list_of_declarations
    assert_equal "version-from is not a mapping", problem([PIN])
  end

  def test_refuses_a_line_beside_packages
    assert_equal "version-from declares the version of a repository of one project, beside packages: leave it " \
                 "out, and let each package's changelog call for its versions",
                 problem(PIN, "packages" => [{ "prefix" => "a/", "changelog" => "a.md" }])
  end

  def test_refuses_a_line_beside_version_files
    assert_equal "version-from is beside a version-files list that isn't empty: Cutter reads the version from the " \
                 "declared line, and writes no version file, so leave version-files out or empty",
                 problem(PIN, "version-files" => [{ "path" => "VERSION", "kind" => "version.rb" }])
  end

  def test_takes_a_line_beside_empty_lists_of_packages_and_version_files
    assert_nil problem(PIN, "packages" => [], "version-files" => [])
  end

  private

  def problem(declaration, others = {})
    Cutter::SettingsCheck.problem({ "version-from" => declaration, **others })&.to_s
  end
end
