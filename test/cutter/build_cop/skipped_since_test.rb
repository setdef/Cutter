# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopSkippedSinceTest < SkippedTestCase
  def test_leaves_a_branch_alone_that_holds_a_revert_of_a_commit_from_then
    revert = commit("revert", "revert: x\n\nThis reverts commit #{SECOND.sha}.\n")
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE, revert], runs: [ci_run(3, revert, nil), *runs])

    assert_equal ["none", []], [decision.action, taken]
  end

  def test_counts_from_a_red_run_in_which_the_job_passed
    hold(runs: runs.insert(2, again(4, SECOND, "failure")))
    hold_jobs(4 => [LINT])

    assert_includes decision.summary, "It tested 2 commits since test last passed, from #{THIRD.short}"
  end

  private

  def runs = held.fetch(:runs).dup
end
