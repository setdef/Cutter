# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectCutShortTest < BisectTestCase
  # GitHub cancels the rest of a matrix once one of its jobs fails.
  CANCELED = Cutter::BuildCop::RedJob.new("test", :canceled)
  SIBLING = Cutter::BuildCop::RedJob.new("test (windows)", :failed, BuildCopClock::LATELY)

  def test_blames_no_commit_for_a_job_that_was_canceled_in_every_attempt_of_its_trial
    tried_with(SECOND, [3, "failure"], [CANCELED])

    assert_equal [["report", "", "10"], true, []], [outputs, decision.stops?, clones.made]
  end

  def test_goes_on_looking_when_another_job_of_its_matrix_failed_in_the_third
    tried_with(SECOND, [3, "failure"], [SIBLING, CANCELED])

    assert_match(/where test \(windows\) and test didn't pass, .* again, less and less often/, decision.summary)
  end

  def test_says_which_job_was_canceled_and_where
    tried_with(SECOND, [3, "failure"], [CANCELED])

    assert_match(/GitHub canceled its job test on .*, which tests #{SECOND.short}, .* until the run has 3 attempts\./,
                 decision.summary)
  end

  def test_runs_the_jobs_of_a_trial_again_when_the_job_was_canceled_in_its_first_rerun
    tried_with(SECOND, [2, "failure"], [SIBLING, CANCELED])

    assert_equal ["rerun", "", "10"], outputs
  end

  def test_counts_a_commit_as_passed_when_only_a_job_of_another_name_was_canceled
    tried_with(SECOND, [2, "failure"], [SIBLING, Cutter::BuildCop::RedJob.new("lint", :canceled)])

    assert_tries(THIRD)
  end

  def test_judges_a_commit_only_by_the_jobs_that_failed_on_the_branch
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("lint", :canceled)])

    assert_match(/to judge #{SECOND.short} by the jobs that failed: test\.\z/, decision.summary)
  end

  def test_passes_a_commit_that_fails_a_job_that_was_canceled_on_the_branch
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("lint", :canceled)])
    tried_with(SECOND, [2, "failure"], [Cutter::BuildCop::RedJob.new("lint")])

    assert_tries(THIRD)
  end
end
