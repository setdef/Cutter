# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopNeverSeenTest < SkippedTestCase
  # GitHub skipped the job that failed in every run before.
  WHY = "The build cop has never seen its job test pass in the runs it read, so it can't tell which commit broke it, " \
        "and reverts nothing for it."

  def initialize(name)
    super
    never_ran
  end

  def test_reports_the_run_and_the_job
    assert_equal [["report", "", "2"],
                  "**trunk**: CI run [2](#{PAGE}/2) failed. #{WHY} trunk stays red until a person fixes it."],
                 [outputs, decision.summary]
  end

  def test_only_reruns_the_failed_jobs_first
    hold(runs: [ci_run(2, BROKE, "failure"), *held.fetch(:runs).drop(1)])

    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_leaves_the_branch_alone_once_it_holds_a_revert_of_a_commit_the_run_tested
    hold(trunk: [*held.fetch(:trunk), commit("undo", "revert: x\n\nThis reverts commit #{BROKE.sha}.\n")])

    assert_equal "none", decision.action
  end

  def test_only_reruns_a_run_whose_commit_was_reverted
    hold(trunk: [*held.fetch(:trunk), commit("undo", "revert: x\n\nThis reverts commit #{BROKE.sha}.\n")],
         runs: [ci_run(2, BROKE, "failure"), *held.fetch(:runs).drop(1)])

    assert_equal [FakeCI::Rerun.new(2)], taken
  end
end
