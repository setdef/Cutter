# frozen_string_literal: true

require "test_helper"
require "cutter/claims"
require "cutter/coverage"
require "support/paths_entry_test_case"

class PathsEntryClaimsTest < PathsEntryTestCase
  FILE = "lib/invoice/version.rb"
  # An entry over the line that Cutter's own kind describes too.
  RUBY = { "paths" => "lib/**/*.rb", "before" => 'VERSION = "', "after" => '"' }.freeze

  def test_leaves_a_line_cutter_finds_to_an_entry_that_covers_it
    stated = found_beside(RUBY)

    assert_equal ["#{FILE} states 0.3.2 on line 2"], stated.map(&:to_s)
  end

  def test_keeps_what_cutter_finds_where_no_entry_covers_it
    stated = found_beside(RUBY.merge("paths" => "docs/*.md"))

    assert_includes stated.map(&:to_s), "#{FILE} states 0.3.2"
  end

  private

  def found_beside(entry)
    hold(FILE => ruby("0.3.2"))
    entries = Cutter::VersionEntries.new("version-files" => [entry]).sole
    project = Cutter::Project.new("CHANGELOG.md", Cutter::ProjectFiles.new(Cutter::UndeclaredFiles, entries))
    project.files_at(github, RELEASED, NEXT).to_a
  end
end
