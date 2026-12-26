# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialSurplusTest < RetrialTestCase
  # The commit's failed job has passed at the commit before, only after it last
  # failed, and other jobs there still run.

  def initialize(name)
    super
    before([1, nil], passed: [JobTimes.passed_after(60)])
    hold(branches: [BRANCH])
  end

  def test_stops_the_rest_of_the_try_and_runs_the_commit_again
    assert_equal [FakeCI::Rerun.new(2), FakeCI::Canceled.new(TRY), FakeCI::Deleted.new(BRANCH)], taken
  end

  def test_is_still_a_step_that_acts
    assert_equal [true, true], [decision.acts?, decision.pending?]
  end

  def test_lets_the_try_go_on_while_a_failed_job_has_yet_to_end_there
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("lint")])

    assert_equal [FakeCI::Rerun.new(2)], taken
  end
end
