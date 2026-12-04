# frozen_string_literal: true

require "test_helper"
require "cutter/changes"
require "cutter/entry"
require "cutter/fix"

class FixTest < Minitest::Test
  def test_is_a_fixed_fix_when_it_adds_only_fixed_entries
    assert_equal [:fixed], kinds("Fixed", "Fixed")
  end

  def test_is_a_security_fix_when_it_adds_only_security_entries
    assert_equal [:security], kinds("Security")
  end

  def test_is_of_both_kinds_when_it_adds_entries_under_both_headings
    assert_equal %i[security fixed], kinds("Security", "Fixed")
  end

  private

  def kinds(*headings)
    entries = headings.each_with_index.map { |heading, at| Cutter::Entry.new(heading, "Change #{at}.") }
    Cutter::Fix.new("1" * 40, Cutter::Changes.new(entries)).kinds
  end
end
