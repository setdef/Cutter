# frozen_string_literal: true

require "test_helper"
require "cutter/new_changes"
require "support/late_entries_test_case"

class NewChangesLateTest < LateEntriesTestCase
  def test_calls_for_a_version_and_lists_the_entry_in_its_notes
    recorded
    code([], REBASED)
    changes = news.changes

    assert_equal ["0.4.1", "### Fixed\n\n- #{SENDS}\n"],
                 [changes.version_after(news.previous.version).to_s, changes.notes]
  end

  def test_counts_it_beside_the_new_entries_under_unreleased
    recorded
    code(["Export."], REBASED)

    assert_equal ["Export.", SENDS], new_texts
  end

  def test_counts_once_an_entry_that_is_under_unreleased_too
    recorded
    code([SENDS], REBASED)

    assert_equal [SENDS], new_texts
  end

  private

  def news = Cutter::NewChanges.new(changelog, history)

  def new_texts = news.changes.map(&:text)
end
