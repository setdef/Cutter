# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectStoppedTest < BisectTestCase
  # The build cop stops a trial's other jobs once the job that failed on the
  # branch has ended there.
  WINDOWS = Cutter::BuildCop::RedJob.new("windows", :canceled)
  FAILED = JobTimes.numbered(JobTimes::ENDED, 7)

  def test_goes_on_once_the_job_has_passed_and_stops_the_rest
    deleted = branched(SECOND)
    ended([1, nil], [WINDOWS], ["test"])

    assert_equal [*starts.of(THIRD), FakeCI::Canceled.new(10), *deleted], taken
  end

  def test_lets_the_rest_run_on_once_the_job_has_failed
    branched(SECOND)
    ended([1, nil], [FAILED, WINDOWS])

    assert_equal ["none", []], [decision.action, taken]
  end

  def test_counts_the_pass_once_the_trial_was_stopped
    ended([1, "cancelled"], [WINDOWS], ["test"])

    assert_tries(THIRD)
  end

  def test_runs_the_job_alone_again_when_it_failed_there_once
    ended([1, "cancelled"], [FAILED, WINDOWS])

    assert_equal [FakeCIAttempts::JobRerun.new(7)], taken
  end

  def test_counts_the_commit_as_failing_once_the_job_failed_again
    ended([2, "cancelled"], [FAILED, WINDOWS])

    assert_tries(FIRST)
  end

  def test_runs_that_job_alone_again_at_the_commit_after_a_try
    ended([2, "cancelled"], [FAILED, WINDOWS])

    assert_equal [*starts.of(FIRST), FakeCIAttempts::JobRerun.new(7)], taken
  end

  private

  def ended(attempt, red, passed = [])
    tried_with(SECOND, attempt, red)
    hold(passed: { 10 => passed })
  end
end
