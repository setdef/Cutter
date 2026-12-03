# frozen_string_literal: true

require "test_helper"
require "cutter/changes"

class ChangesFixTest < Minitest::Test
  PRINTS = Cutter::Entry.new("Fixed", "Prints.")
  LEAK = Cutter::Entry.new("Security", "Hides the token.")
  READS = Cutter::Entry.new("Added", "Reads CSV.")

  def test_is_a_fix_when_each_entry_is_fixed_or_security
    assert_predicate Cutter::Changes.new([PRINTS, LEAK]), :fix?
  end

  def test_is_no_fix_with_no_entries
    refute_predicate Cutter::Changes.new([]), :fix?
  end

  def test_is_no_fix_when_an_entry_raises_more_than_a_patch
    refute_predicate Cutter::Changes.new([PRINTS, READS]), :fix?
  end

  def test_is_no_fix_when_a_fixed_entry_is_breaking
    refute_predicate Cutter::Changes.new([Cutter::Entry.new("Fixed", "**Breaking:** Prints in UTC.")]), :fix?
  end
end
