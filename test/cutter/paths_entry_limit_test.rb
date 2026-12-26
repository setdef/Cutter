# frozen_string_literal: true

require "test_helper"
require "support/paths_entry_test_case"

class PathsEntryLimitTest < PathsEntryTestCase
  LIMIT = Cutter::ProjectEntries::MOST

  def test_reads_as_many_files_as_the_limit
    hold(pages("docs", LIMIT))

    assert_equal LIMIT, stated(DOCS).files.size
  end

  def test_covers_nothing_and_says_so_past_the_limit_of_all_entries_together
    hold(pages("docs", LIMIT).merge(pages("notes", 1)))

    assert_equal "the paths of version-files match 201 files, and Cutter reads at most 200 in one run",
                 Cutter::StatedFiles.said(stated(DOCS, NOTES).to_a)
  end

  def test_counts_a_file_that_two_entries_match_once
    hold(pages("docs", LIMIT))
    again = DOCS.merge("before" => "tag: ", "after" => "")

    assert_equal 1, behind(DOCS, again).grep(/covers no place/).size
  end
end
