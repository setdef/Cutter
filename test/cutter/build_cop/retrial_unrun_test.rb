# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialUnrunTest < RetrialTestCase
  # The commit before's run in which GitHub skipped the job that failed.

  def test_reverts_when_the_failed_job_doesnt_run_on_the_branch
    before([1, "success"], passed: ["lint"])

    untried = "though the commit before it, #{PASSED.short}, wasn't tried again"

    assert_equal [["revert", BROKE.sha, "2"], untried], [outputs, decision.summary[/though .*? again/]]
  end

  def test_deletes_the_branch_after_that_revert
    before([1, "success"], passed: ["lint"])
    hold(branches: [BRANCH])

    assert_equal FakeCI::Deleted.new(BRANCH), taken.last
  end

  def test_reruns_the_commit_before_when_a_failed_job_may_have_kept_the_other_from_running
    before([1, "failure"], red: [Cutter::BuildCop::RedJob.new("lint")], passed: [])

    assert_equal ["rerun", "", "9"], outputs
  end

  def test_reverts_nothing_when_a_job_it_needs_fails_at_both
    before([2, "failure"], red: [JobTimes.red(BuildCopClock::LATELY)], passed: [])
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("package")])

    assert_equal "report", decision.action
  end

  def test_reverts_nothing_when_the_job_is_canceled_there_in_every_attempt
    before([3, "failure"], red: [Cutter::BuildCop::RedJob.new("test", :canceled)], passed: [])

    assert_equal ["report", true], [decision.action, decision.summary.include?("reverts nothing")]
  end
end
