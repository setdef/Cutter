# frozen_string_literal: true

require "test_helper"
require "support/late_entries_test_case"

class LateEntriesEditedTest < LateEntriesTestCase
  # Edits of a dated section that a person makes on purpose.
  KEEPS = "`invoice void` keeps its number."

  def test_releases_nothing_for_an_entry_reworded_with_code
    recorded
    code([], { **RECORDED, "0.3.2" => ["`invoice total` rounds to a cent."] })

    assert_equal [[], []], told_apart
  end

  def test_releases_nothing_for_an_entry_of_the_newest_release_reworded_twice
    released([FIXES, SENDS], RELEASED)
    [FIXES, "`invoice void` keeps a number.", KEEPS].each { |text| code([], { **RELEASED, "0.4.0" => [text, SENDS] }) }

    assert_equal [[], []], told_apart
  end

  def test_releases_a_late_entry_that_a_later_commit_reworded
    recorded
    code([], REBASED)
    code([], { **RECORDED, "0.4.0" => [FIXES, "`invoice send` tries again."] })

    assert_equal [["`invoice send` tries again."], []], told_apart
  end

  def test_asks_for_no_commit_when_no_section_changed
    recorded
    code(["Export."], RECORDED)
    github = trunk.github
    late(github).doubted

    refute_includes github.requests, :commits
  end
end
