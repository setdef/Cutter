# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopFailedOnceBesideTest < RetrialTestCase
  # `test` failed twice, and `deploy` ran for the first time in the newest
  # attempt, and failed once.
  BOTH = [TEST, Cutter::BuildCop::RedJob.new("deploy")].freeze
  FIRST = HeldCI::Ended.new(JobTimes.first([TEST]), [])

  def test_reverts_the_commit_for_the_job_that_failed_twice_alone
    hold_jobs(2 => BOTH)
    judged

    assert clones.events.first.last.end_with?("\n\n- test\n")
  end

  def test_runs_the_other_again_before_it_leaves_the_branch_to_a_person
    before([2, "failure"])
    hold_jobs(2 => BOTH, TRY => [JobTimes.red(BuildCopClock::LATELY)])

    assert_equal ["rerun", "", "2"], judged
  end

  private

  def judged
    answer_attempts { |*asked| FIRST if asked == [2, 1] }
    outputs
  end
end
