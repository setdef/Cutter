# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectJudgedTest < BisectTestCase
  def test_tries_the_earlier_half_after_a_commit_that_fails
    failing(SECOND)

    assert_tries(FIRST)
  end

  def test_tries_the_later_half_after_a_commit_that_passes
    passing(SECOND)

    assert_tries(THIRD)
  end

  def test_counts_a_commit_whose_other_jobs_failed_as_passed
    tried_with(SECOND, "failure", [Cutter::BuildCop::RedJob.new("lint", runner: true)])

    assert_tries(THIRD)
  end

  def test_counts_a_commit_whose_job_never_got_a_runner_as_passed
    tried_with(SECOND, "failure", [Cutter::BuildCop::RedJob.new("test", runner: false)])

    assert_tries(THIRD)
  end

  def test_tries_a_commit_again_whose_runs_were_all_canceled
    tried(SECOND, ci_run(10, SECOND, "cancelled"))

    assert_tries(SECOND)
  end

  def test_tries_the_parent_of_the_first_commit_when_it_fails
    failing(SECOND)
    failing(FIRST)

    assert_tries(PARENT)
  end
end
