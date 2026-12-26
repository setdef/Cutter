# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialAgainTest < RetrialTestCase
  def test_reverts_when_the_commit_fails_once_more_after_the_commit_before_passed
    before([1, "success"], passed: [JobTimes.passed_after(60)])
    hold(jobs: { 2 => [JobTimes.red(JobTimes::ENDED + 600)], TRY => [] })

    assert_equal "revert", decision.action
  end

  def test_reverts_for_the_job_that_passes_before_it_whatever_the_others_do
    before([2, "failure"], red: [TEST], passed: ["lint"])
    hold(jobs: { 2 => [TEST, Cutter::BuildCop::RedJob.new("lint")], TRY => [TEST] })

    assert_equal ["revert", true], [decision.action, decision.summary.include?("passes lint in")]
  end
end
