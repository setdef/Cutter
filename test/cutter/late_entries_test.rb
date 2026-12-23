# frozen_string_literal: true

require "test_helper"
require "support/late_entries_test_case"

class LateEntriesTest < LateEntriesTestCase
  def test_counts_an_entry_that_a_commit_of_code_added_under_a_dated_section_as_new
    recorded
    code([], REBASED)

    assert_equal [[SENDS], []], told_apart
  end

  def test_calls_for_a_version_and_lists_the_entry_in_its_notes
    recorded
    code([], REBASED)
    released = news
    changes = released.changes

    assert_equal ["0.4.1", "### Fixed\n\n- #{SENDS}\n"],
                 [changes.version_after(released.previous.version).to_s, changes.notes]
  end

  def test_says_which_entry_it_counts_as_new_and_why
    recorded
    code([], REBASED)

    assert_equal "no new entry under Unreleased. Cutter counts \"#{SENDS}\" under ## [0.4.0] in CHANGELOG.md at 2 as " \
                 "new, since v0.4.0 didn't list it and a commit that changed more than documentation added it",
                 news.described
  end

  def test_counts_it_beside_the_new_entries_under_unreleased
    recorded
    code(["Export."], REBASED)

    assert_equal [["Export.", SENDS], []], told_apart
  end

  def test_counts_an_entry_that_a_merge_moved_from_unreleased_as_new
    # The branch's first parent never had the record commit.
    code([FIXES, SENDS], RELEASED)
    documentation([], REBASED)

    assert_equal [[SENDS], []], told_apart
  end

  def test_counts_once_an_entry_that_is_under_unreleased_too
    recorded
    code([SENDS], REBASED)

    assert_equal [[SENDS], []], told_apart
  end

  def test_counts_an_entry_as_new_whatever_section_it_is_in_and_text_it_has
    # Under an older section, and with the text of an entry that the release
    # listed.
    recorded
    code([], { "0.4.0" => [FIXES, FIXES], "0.3.2" => [*RELEASED.fetch("0.3.2"), SENDS] })

    assert_equal [[FIXES, SENDS], []], told_apart
  end

  def test_counts_an_entry_added_under_the_section_of_the_first_release_as_new
    trunk.untagged
    trunk.tag("v0.4.0")
    recorded
    code([], REBASED)

    assert_equal [[SENDS], []], told_apart
  end

  def test_counts_nothing_before_the_first_release
    trunk.untagged
    code([], REBASED)

    assert_equal [[], []], told_apart
  end
end
