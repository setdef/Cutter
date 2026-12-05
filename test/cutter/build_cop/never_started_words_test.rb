# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopNeverStartedWordsTest < BisectTestCase
  def test_says_it_in_the_revert_s_message
    hold_never_started(trunk: [PASSED, BROKE])
    decision

    assert_equal "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n\nCI never started, in #{PAGE}/2.\n",
                 clones.made.last.events.first.last
  end

  def test_says_it_in_a_report
    hold_never_started(runs: [ci_run(2, BROKE, "failure")])

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) never started. No earlier CI run on trunk passed among the " \
                 "runs the build cop read, so it can't tell which commits this run tested. trunk stays red " \
                 "until a person fixes it.", decision.summary
  end

  def test_says_it_when_the_branch_holds_a_revert_of_a_commit_it_tested
    hold_never_started(trunk: [PASSED, BROKE, revert_of(BROKE)])

    assert_includes decision.summary, "never started, and trunk holds "
  end

  private

  def revert_of(commit) = commit("revert", "revert: x\n\nThis reverts commit #{commit.sha}.\n")
end
