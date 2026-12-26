# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopAddedAmongTest < BisectTestCase
  # One commit of a batch added the job `audit`, which fails.
  AUDIT = Cutter::BuildCop::RedJob.new("audit")

  def initialize(name)
    super
    hold_jobs(2 => [AUDIT])
    hold(passed: { 1 => %w[test lint] }, lacking: { 1 => ["audit"] })
  end

  def test_bisects_the_batch
    assert_tries(SECOND)
  end

  def test_reverts_the_commit_that_added_the_job
    # SECOND's trial, the first, has the ID 10.
    tried_with(SECOND, [1, "success"], [])
    hold(lacking: { 1 => ["audit"], 10 => ["audit"] })
    tried_with(THIRD, [2, "failure"], [AUDIT])

    assert_equal ["revert", THIRD.sha, "2"], outputs
  end

  def test_goes_on_to_an_earlier_commit_when_the_job_is_there
    tried_with(SECOND, [2, "failure"], [AUDIT])

    assert_tries(FIRST)
  end
end
