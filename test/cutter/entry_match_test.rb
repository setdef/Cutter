# frozen_string_literal: true

require "test_helper"
require "support/entry_match_test_case"

class EntryMatchTest < EntryMatchTestCase
  def test_counts_an_entry_with_the_text_of_a_released_one_as_released
    released(EXPORT, ROUNDS)

    assert_equal [[IMPORT], [], []], judged([ROUNDS, EXPORT, IMPORT])
  end

  def test_counts_an_entry_reworded_in_a_released_ones_place_as_released
    released(EXPORT, ROUNDS)
    reworded = Cutter::Entry.new("Changed", "`invoice total` rounds each line to cents.")

    assert_equal [[VOIDS], [reworded], []], judged([EXPORT, reworded, VOIDS])
  end

  def test_counts_an_entry_reworded_under_another_heading_in_its_place_as_released
    released(EXPORT, ROUNDS)
    reworded = Cutter::Entry.new("Fixed", "`invoice total` rounds to cents again.")

    assert_equal [[], [reworded], []], judged([EXPORT, reworded])
  end

  def test_counts_an_entry_reworded_on_two_of_its_lines_as_one_released_entry
    released(Cutter::Entry.new("Changed", "`invoice total` rounds:\n  - on each line\n  - on the sum"))
    reworded = Cutter::Entry.new("Changed", "`invoice total` rounds half up:\n  - on each line\n  - on the total")

    assert_equal [[VOIDS], [reworded], []], judged([reworded, VOIDS])
  end

  def test_counts_every_entry_as_new_where_no_released_one_went
    released(EXPORT)

    assert_equal [[VOIDS, SENDS], [], []], judged([EXPORT, VOIDS, SENDS])
  end
end
