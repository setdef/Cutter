# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialOrderTest < RetrialTestCase
  # The commit's job failed until JobTimes::STARTED, and failed again from then
  # to JobTimes::ENDED.

  def test_reverts_when_the_commit_failed_again_from_when_the_commit_before_passed
    passed_at(JobTimes::STARTED)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_runs_the_commit_alone_again_when_the_commit_before_passed_only_after_that
    passed_at(JobTimes::STARTED + 1)

    assert_equal [["rerun", "", "2"], [FakeCI::Rerun.new(2)]], [outputs, taken]
  end

  def test_runs_both_again_when_the_commit_before_passed_only_before_the_commit_failed
    passed_at(JobTimes::STARTED - 1)

    assert_equal [["rerun", "", "2"], [FakeCIAttempts::JobRerun.new(5), FakeCI::Rerun.new(2)]], [outputs, taken]
  end

  def test_runs_the_commit_again_at_once_while_other_jobs_of_the_commit_before_run
    before([1, nil], passed: [JobTimes.passed_after(60)])

    assert_equal FakeCI::Rerun.new(2), taken.first
  end

  def test_waits_for_the_commit_before_when_it_passed_too_early_and_goes_on
    before([1, nil], passed: [JobTimes.passed("test", JobTimes::STARTED - 1)])

    assert_equal "none", decision.action
  end

  def test_reverts_nothing_on_a_job_with_no_time
    passed_at(nil)

    assert_equal "rerun", decision.action
  end

  private

  def passed_at(started) = before([1, "success"], passed: [JobTimes.passed("test", started, 5)])
end
