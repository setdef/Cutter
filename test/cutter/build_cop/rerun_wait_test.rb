# frozen_string_literal: true

require "test_helper"
require "support/build_cop_attempt_test_case"

class BuildCopRerunWaitTest < BuildCopAttemptTestCase
  def initialize(name)
    super
    after(again(2, BROKE, nil), [2, 1] => FAILED_FIRST)
  end

  def test_waits_for_a_rerun_that_hasnt_ended
    assert_equal ["none", "", ""], outputs
  end

  def test_says_which_attempt_it_waits_for
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed, and its attempt 2 hasn't ended, so the build cop waits " \
                 "for it.", decision.summary
  end

  def test_reverts_nothing_and_leaves_the_branch_alone
    assert_equal [false, false], [decision.stops?, clones.made.any?]
  end

  def test_asks_for_no_commit_but_cutters
    decision

    assert_empty github.requests - %i[attempt own_commits]
  end

  def test_waits_for_the_third_attempt_after_a_second_that_failed
    after(attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, nil)), [2, 2] => SECOND_FAILED)

    assert_match(/its attempt 3 hasn't ended/, decision.summary)
  end
end
