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

  def test_says_it_counts_several_entries_in_one_sentence
    other = Cutter::Entry.new("Fixed", "`invoice send` waits.")
    counted = Cutter::RewordingDoubt.new([KEEPS, other], "v0.3.2", "CHANGELOG.md").counted.first

    assert_match(/keeps the invoice's number:" and "`invoice send` waits\." in .* alone reworded them\z/, counted)
  end

  def test_says_nothing_of_no_entries
    assert_empty NONE.counted
  end
end
