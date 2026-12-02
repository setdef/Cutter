# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/shown_branch"

class BuildCopBranchNameTest < BuildCopTestCase
  include ShownBranch

  LATER = commit("reads TSV")
  REVERT = commit("revert", "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")

  def test_shows_a_green_branch_as_the_text_it_is
    hold(runs: [ci_run(3, LATER, "success"), *RUNS])

    assert_equal "**#{SHOWN}**: #{SHOWN} is green: CI run [3](#{PAGE}/3) passed on #{LATER.short}, so there is " \
                 "nothing to do.", decision.summary
  end

  def test_shows_a_branch_with_no_run_that_counts_as_the_text_it_is
    hold(runs: [ci_run(3, LATER, "cancelled")])

    assert_includes decision.summary, "**#{SHOWN}**: no CI run on #{SHOWN} passed or failed"
  end

  def test_shows_a_branch_that_waits_for_a_rerun_as_the_text_it_is
    hold(runs: [again(2, BROKE, nil), ci_run(1, PASSED, "success")],
         attempts: { [2, 1] => Cutter::BuildCop::Attempt.new(1, "failure") })

    assert_includes decision.summary, "**#{SHOWN}**: CI run [2](#{PAGE}/2) failed, and its attempt 2 hasn't ended"
  end

  def test_shows_a_branch_that_holds_a_revert_as_the_text_it_is
    hold(trunk: [PASSED, BROKE, REVERT])

    assert_includes decision.summary, "**#{SHOWN}**: CI run [2](#{PAGE}/2) failed, and #{SHOWN} holds #{REVERT.short}"
  end
end
