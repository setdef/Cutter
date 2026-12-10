# frozen_string_literal: true

require "test_helper"
require "support/entry_match_test_case"

class EntryMatchRiseTest < EntryMatchTestCase
  BREAKS = Cutter::Entry.new("Changed", "**Breaking:** `invoice total` rounds to cents.")

  def test_counts_an_entry_marked_breaking_in_a_released_ones_place_as_new
    released(EXPORT, ROUNDS)

    assert_equal [[BREAKS], [], []], judged([EXPORT, BREAKS])
  end

  def test_counts_an_entry_moved_under_a_heading_of_more_change_in_its_place_as_new
    released(EXPORT, VOIDS)
    moved = Cutter::Entry.new("Changed", "`invoice void` keeps the number.")

    assert_equal [[moved], [], []], judged([EXPORT, moved])
  end

  def test_counts_breaking_entries_in_the_place_of_released_fixes_as_new
    # As v0.10.3 of Cutter was recorded after two commits took out its two
    # fixes and wrote two breaking entries under Changed in their place.
    released(EXPORT, VOIDS, SENDS)
    finds = Cutter::Entry.new("Changed", "**Breaking:** `invoice export` finds the invoices.")

    assert_equal [[finds, BREAKS], [], []], judged([EXPORT, finds, BREAKS])
  end

  def test_counts_as_new_a_breaking_entry_written_beside_a_reworded_one_where_a_fix_went
    released(BREAKS, VOIDS)
    reworded = Cutter::Entry.new("Changed", "**Breaking:** `invoice total` rounds each line to cents.")
    finds = Cutter::Entry.new("Changed", "**Breaking:** `invoice export` finds the invoices.")

    assert_equal [[finds], [reworded], []], judged([reworded, finds])
  end

  def test_counts_as_new_an_entry_added_elsewhere_with_more_change_than_the_released_one_that_went
    released(EXPORT, ROUNDS, VOIDS)

    assert_equal [[BREAKS], [], []], judged([EXPORT, VOIDS, BREAKS])
  end
end
