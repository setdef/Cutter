# frozen_string_literal: true

require "test_helper"
require "support/late_entries_test_case"

class LateEntriesDoubtedTest < LateEntriesTestCase
  DOUBTED = ["\"#{SENDS}\" under ## [0.4.0]"].freeze

  def test_doubts_an_entry_that_only_a_commit_of_documentation_added
    recorded
    documentation([], REBASED)

    assert_equal [[], DOUBTED], told_apart
  end

  def test_doubts_an_entry_among_more_commits_than_it_asks_about
    recorded
    100.times { code([], REBASED) }

    assert_equal [[], DOUBTED], told_apart
  end
end
