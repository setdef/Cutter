# frozen_string_literal: true

require "test_helper"
require "support/left_behind_test_case"

class LeftAloneTest < LeftBehindTestCase
  WAITS = Cutter::BuildCop::RedJob.new("test", :stranded)

  def test_leaves_the_version_whose_run_still_tests_it
    behind(GREEN, ran(nil))

    assert_equal "none", decision.action
  end

  def test_leaves_the_version_whose_failed_jobs_run_again
    behind(GREEN, ran(nil, attempt: 2))

    assert_equal "none", decision.action
  end

  def test_runs_the_failed_jobs_again_first
    behind(GREEN, ran("failure"))

    assert_equal %w[rerun 2], [decision.action, decision.run]
  end

  def test_runs_a_job_that_got_no_runner_again_for_a_day
    behind(GREEN, ran("failure", attempt: 2), jobs: { 2 => [WAITS] })

    assert_equal "rerun", decision.action
  end
end
