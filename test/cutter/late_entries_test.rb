# frozen_string_literal: true

require "test_helper"
require "support/late_entries_test_case"

class LateEntriesTest < LateEntriesTestCase
  def test_counts_an_entry_that_a_commit_of_code_added_under_a_dated_section_as_new
    recorded
    code([], REBASED)

    assert_equal [[SENDS], []], told_apart
  end

  def test_counts_an_entry_that_a_merge_moved_from_unreleased_as_new
    # The branch's first parent never had the record commit.
    code([FIXES, SENDS], RELEASED)
    documentation([], REBASED)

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
