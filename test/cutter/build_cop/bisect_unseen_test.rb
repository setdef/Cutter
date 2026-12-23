# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectUnseenTest < BisectTestCase
  LINT = Cutter::BuildCop::RedJob.new("lint", runner: true)

  def test_reports_a_trial_that_passed_without_the_job_that_failed_on_the_branch
    without_test(SECOND, [1, "success"])

    assert_equal [["report", "", "2"], true, []], [outputs, decision.stops?, github.changes]
  end

  def test_says_which_job_didnt_run_and_where
    without_test(SECOND, [1, "success"])

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. Its job test didn't run in CI run [10](#{PAGE}/10), on " \
                 "`#{BRANCHES.fetch(SECOND)}`, which tests #{SECOND.short}, so the build cop can't tell whether that " \
                 "commit fails it, and reverts nothing. trunk stays red until a person fixes it.", decision.summary
  end

  def test_reports_a_trial_whose_needed_job_failed_again_so_that_github_skipped_the_job
    without_test(SECOND, [2, "failure"], [LINT])
    hold(passed: { 10 => [] })

    assert_match(/Its job test didn't run .* reverts nothing/, decision.summary)
  end

  def test_runs_the_needed_job_of_a_trial_again_first
    without_test(SECOND, [1, "failure"], [LINT])

    assert_match(/CI run \[10\].* runs its failed jobs again: lint/, decision.summary)
  end

  def test_reports_the_parent_of_the_first_commit_when_the_job_didnt_run_there
    failing(SECOND)
    failing(FIRST)
    without_test(PARENT, [1, "success"])

    assert_match(/didn't run in CI run .*, which tests #{PARENT.short}/, decision.summary)
  end
end
