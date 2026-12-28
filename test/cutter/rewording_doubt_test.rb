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
    assert_equal ["Cutter counts \"`invoice void` keeps the invoice's number:\" in CHANGELOG.md at 4f2a9c1 as " \
                  "v0.3.2's, since only commits that change documentation alone reworded it"],
                 @doubt.counted
  end

  def test_says_it_took_one_entry_out_and_when_to_add_it_again
    assert_equal ["Cutter took \"`invoice void` keeps the invoice's number:\" in CHANGELOG.md at 4f2a9c1 out of " \
                  "## [Unreleased] with v0.3.2's entries, since only commits that change documentation alone " \
                  "reworded it; add it again if it states a change that v0.3.2 doesn't have"],
                 @doubt.taken
  end

  def test_says_nothing_of_no_entries
    assert_equal [[], []], [NONE.counted, NONE.taken]
  end
end
