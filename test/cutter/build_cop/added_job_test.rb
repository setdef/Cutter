# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopAddedJobTest < RetrialTestCase
  # BROKE added the job `audit`, which fails. No run before has it.
  AUDIT = Cutter::BuildCop::RedJob.new("audit")

  def initialize(name)
    super
    before([1, "success"], passed: %w[test lint])
    hold(jobs: { 2 => [AUDIT], TRY => [] }, passed: { 1 => %w[test lint], TRY => %w[test lint] },
         lacking: { 1 => ["audit"], TRY => ["audit"] })
  end

  def test_tries_the_commit_before_first
    never_tried

    assert_equal [*STARTED, FakeCI::Rerun.new(2)], taken
  end

  def test_reverts_the_commit_when_the_commit_before_has_no_such_job
    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_says_that_the_commit_before_has_no_such_job
    assert_includes decision.summary, "while the commit before it, #{PASSED.short}, has no audit in CI run [9]"
  end

  def test_only_reruns_a_job_that_failed_once
    failed_once

    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_reverts_nothing_when_the_commit_before_has_the_job_now_and_fails_it
    # The job is in a workflow of another repository, at a ref that moved.
    lately = Cutter::BuildCop::RedJob.new("audit", :failed, BuildCopClock::LATELY)
    @tried = { BRANCH => [again(TRY, PASSED, "failure")] }
    hold(jobs: { 2 => [AUDIT], TRY => [lately] }, lacking: { 1 => ["audit"] })

    assert_equal ["report", BROKE.sha, "2"], outputs
  end

  def test_says_what_passed_and_what_wasnt_there
    hold_jobs(2 => [AUDIT, TEST])
    hold(lacking: { TRY => ["audit"] })

    assert_includes decision.summary, "passes test in CI run [9]"
  end
end
