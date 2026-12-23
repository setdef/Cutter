# frozen_string_literal: true

require "test_helper"
require "support/entries_since_test_case"

class EntriesSinceTest < EntriesSinceTestCase
  ROUNDS = "`invoice total` rounds to cents."
  CENTS = "`invoice total` rounds each line to cents."
  HALVES = "`invoice total` rounds each line to cents, and halves to even."
  SENDS = "`invoice send` retries."
  RETRIES = "`invoice send` tries again."

  def initialize(name)
    super
    release(ROUNDS)
  end

  def test_follows_an_entry_through_each_commit_of_documentation
    documentation(CENTS)
    documentation(HALVES)

    assert_equal [[], [HALVES]], told_apart
  end

  def test_counts_an_entry_as_new_once_a_commit_of_code_changed_it
    code(CENTS)
    documentation(HALVES)

    assert_equal [[HALVES], []], told_apart
  end

  def test_follows_an_entry_past_a_commit_of_code_that_leaves_it_alone
    code(ROUNDS, SENDS)
    documentation(CENTS, SENDS)

    assert_equal [[SENDS], [CENTS]], told_apart
  end

  def test_counts_entries_reworded_side_by_side_as_new_when_one_of_them_was
    code(ROUNDS, SENDS)
    documentation(CENTS, RETRIES)

    assert_equal [[CENTS, RETRIES], []], told_apart
  end

  def test_counts_an_entry_added_beside_one_the_same_commit_reworded_as_new_with_it
    documentation(CENTS, SENDS)

    assert_equal [[CENTS, SENDS], []], told_apart
  end

  def test_asks_for_no_commit_when_entries_were_only_added
    code(ROUNDS, SENDS)

    refute_includes asked, :commits
  end

  def test_asks_for_no_commit_when_entries_only_went
    code

    refute_includes asked, :commits
  end
end
