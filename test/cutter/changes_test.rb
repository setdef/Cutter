# frozen_string_literal: true

require "test_helper"
require "cutter/changes"

class ChangesTest < Minitest::Test
  READS = Cutter::Entry.new("Added", "Reads CSV.")
  WRITES = Cutter::Entry.new("Added", "Writes CSV.")
  PRINTS = Cutter::Entry.new("Fixed", "Prints.")
  ROUNDS = Cutter::Entry.new("Fixed", "Rounds.")

  def test_keeps_the_entries_an_earlier_listing_lacks
    changes = Cutter::Changes.new([READS, WRITES]).since(Cutter::Changes.new([READS]))

    assert_equal ["Writes CSV."], changes.map(&:text)
  end

  def test_takes_away_one_entry_for_each_an_earlier_listing_has
    changes = Cutter::Changes.new([READS, WRITES, READS]).since(Cutter::Changes.new([READS]))

    assert_equal ["Writes CSV.", "Reads CSV."], changes.map(&:text)
  end

  def test_compares_entries_by_their_text_whatever_their_heading
    changed = Cutter::Changes.new([Cutter::Entry.new("Changed", "Reads CSV.")])

    assert_empty changed.since(Cutter::Changes.new([READS]))
  end

  def test_raises_the_version_by_the_largest_change_of_its_entries
    assert_equal "1.4.0", Cutter::Changes.new([PRINTS, WRITES]).version_after(Cutter::Version.parse("1.3.2")).to_s
  end

  def test_writes_notes_under_each_heading_in_the_order_the_changelog_has
    assert_equal "### Fixed\n\n- Prints.\n- Rounds.\n\n### Added\n\n- Reads CSV.\n",
                 Cutter::Changes.new([PRINTS, READS, ROUNDS]).notes
  end
end
