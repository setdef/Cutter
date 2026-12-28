# frozen_string_literal: true

require "test_helper"
require "cutter/changes"
require "cutter/entry_count"

class EntryCountTest < Minitest::Test
  def self.count(*headings)
    entries = headings.each_with_index.map { |heading, index| Cutter::Entry.new(heading, "Entry #{index}.") }
    Cutter::EntryCount.new(Cutter::Changes.new(entries)).to_s
  end

  def test_says_the_heading_of_a_single_entry
    assert_equal "1 new entry under Unreleased, under Added", self.class.count("Added")
  end

  def test_says_both_when_two_entries_are_under_one_heading
    assert_equal "2 new entries under Unreleased, both under Fixed", self.class.count("Fixed", "Fixed")
  end

  def test_says_all_when_more_entries_are_under_one_heading
    assert_equal "3 new entries under Unreleased, all under Fixed", self.class.count("Fixed", "Fixed", "Fixed")
  end

  def test_gives_each_headings_share_in_the_changelogs_order
    assert_equal "4 new entries under Unreleased, one of them under Added, one under Changed, and 2 under Fixed",
                 self.class.count("Added", "Changed", "Fixed", "Fixed")
  end

  def test_keeps_the_order_of_the_headings_even_when_it_is_not_alphabetical
    assert_equal "3 new entries under Unreleased, 2 of them under Fixed and one under Added",
                 self.class.count("Fixed", "Added", "Fixed")
  end

  def test_says_how_many_of_them_are_under_the_first_heading
    assert_equal "3 new entries under Unreleased, 2 of them under Added and one under Fixed",
                 self.class.count("Added", "Fixed", "Added")
  end
end
