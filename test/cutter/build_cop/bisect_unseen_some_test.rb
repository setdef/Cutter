# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectUnseenSomeTest < BisectTestCase
  def setup
    # Two jobs failed on the branch, and the trials' runs have no job named
    # `package`.
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("package", runner: true)])
  end

  def test_reports_a_trial_that_ran_only_some_of_the_jobs_that_failed_on_the_branch
    passing(SECOND)

    assert_includes decision.summary, "Its job package didn't run in CI run"
  end

  def test_counts_a_commit_as_failing_that_fails_one_of_the_jobs_and_skips_another
    failing(SECOND)

    assert_tries(FIRST)
  end
end
