# frozen_string_literal: true

require "test_helper"
require "cutter/entry"
require "cutter/rewording_doubt"

class RewordingDoubtTest < Minitest::Test
  KEEPS = Cutter::Entry.new("Fixed", "`invoice void` keeps the invoice's number:\n  - on paper\n  - in the PDF")

  NONE = Cutter::RewordingDoubt.new([], nil, "CHANGELOG.md at 4f2a9c1")

  def initialize(name)
    super
    @doubt = Cutter::RewordingDoubt.new([KEEPS], "v0.3.2", "CHANGELOG.md at 4f2a9c1")
  end

  def test_says_it_counts_one_entry_as_the_releases_by_its_first_line
    assert_equal ["Cutter can't tell whether \"`invoice void` keeps the invoice's number:\" in CHANGELOG.md at " \
                  "4f2a9c1 is a new entry or one of v0.3.2's reworded or moved, so it counts it as v0.3.2's"],
                 @doubt.counted
  end

  def test_says_it_took_one_entry_out_and_to_add_it_again_if_it_is_new
    assert @doubt.taken.first.end_with?(", so it took it out of ## [Unreleased] with v0.3.2's entries; " \
                                        "add it again if it is new")
  end

  def test_says_nothing_of_no_entries
    assert_equal [[], []], [NONE.counted, NONE.taken]
  end
end
