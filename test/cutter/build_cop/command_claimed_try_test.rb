# frozen_string_literal: true

require "test_helper"
require "support/claimed_try_test_case"

class BuildCopCommandClaimedTryTest < ClaimedTryTestCase
  def test_leaves_alone_a_try_that_another_branch_waits_for
    release(again(2, BROKE, "failure"))

    assert_empty changes
  end

  def test_says_only_that_the_branch_is_green_then
    release(again(2, BROKE, "failure"))
    changes

    refute_includes summary, "no more"
  end

  def test_leaves_it_alone_while_that_branchs_own_rerun_goes_on
    release(again(2, BROKE, nil))

    assert_empty changes
  end

  def test_ends_it_once_no_other_branch_waits_for_it
    release(again(2, BROKE, "success"))

    assert_equal [FakeCI::Canceled.new(9), FakeCI::Deleted.new(TRY)], changes
  end
end
