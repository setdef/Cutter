# frozen_string_literal: true

require "test_helper"
require "support/paths_entry_test_case"

class PathsEntryTreeTest < PathsEntryTestCase
  PACKAGES = [{ "prefix" => "invoice/", "changelog" => "a.md", "version-files" => [DOCS] },
              { "prefix" => "receipt/", "changelog" => "b.md", "version-files" => [NOTES] }].freeze

  def test_counts_the_files_of_every_packages_entries
    hold(pages("docs", Cutter::ProjectEntries::MOST).merge(pages("notes", 1)))
    invoice = Cutter::FileSettings.new("packages" => PACKAGES).packages.to_a.fetch(0)

    assert_match(/match 201 files/, invoice.files_at(github, RELEASED, NEXT).other_than(NEXT.version).join)
  end

  def test_says_when_github_lists_only_part_of_the_files
    def github.tree(_commit) = nil

    assert_equal ["GitHub lists only part of the commit's files, so Cutter can't match the paths of version-files"],
                 behind(DOCS)
  end
end
