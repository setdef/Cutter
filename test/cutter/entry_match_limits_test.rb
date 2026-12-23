# frozen_string_literal: true

require "test_helper"
require "support/entry_match_test_case"

class EntryMatchLimitsTest < EntryMatchTestCase
  def test_counts_two_entries_reworded_side_by_side_as_released
    released(EXPORT, IMPORT, ROUNDS)
    export = Cutter::Entry.new("Added", "`invoice export` writes a CSV file of every invoice.")
    import = Cutter::Entry.new("Added", "`invoice import` reads a CSV file of invoices.")

    assert_equal [[], [export, import]], judged([export, import, ROUNDS])
  end

  def test_counts_an_entry_reworded_into_one_from_two_as_released
    released(EXPORT, IMPORT, ROUNDS)
    both = Cutter::Entry.new("Added", "`invoice export` and `invoice import` write and read CSV files.")

    assert_equal [[], [both]], judged([both, ROUNDS])
  end

  def test_tells_neither_way_of_every_entry_where_fewer_released_ones_were
    released(EXPORT, ROUNDS)
    export = Cutter::Entry.new("Added", "`invoice export` writes a CSV file of every invoice.")

    assert_equal [[], []], judged([export, IMPORT, ROUNDS])
  end

  def test_tells_neither_way_of_an_entry_added_elsewhere_while_a_released_one_went
    released(EXPORT, ROUNDS, VOIDS)
    moved = Cutter::Entry.new("Fixed", "`invoice total` rounds to cents again.")

    assert_equal [[], []], judged([EXPORT, VOIDS, moved])
  end
end
