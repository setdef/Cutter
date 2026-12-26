# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectUnseenSomeTest < BisectTestCase
  def setup
    # Two jobs failed on the branch, and the trials' runs have no job named
    # `package`.
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("package")])
  end

  def test_goes_on_for_the_job_that_ran_in_a_trial_when_another_didnt
    passing(SECOND)

    assert_tries(THIRD)
  end

  def test_names_that_job_alone
    passing(SECOND)

    assert_match(/by the jobs that failed: test\./, decision.summary)
  end

  def test_counts_a_commit_as_failing_that_fails_one_of_the_jobs_and_skips_another
    failing(SECOND)

    assert_tries(FIRST)
  end
end
