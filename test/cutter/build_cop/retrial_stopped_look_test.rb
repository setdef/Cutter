# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialStoppedLookTest < RetrialTestCase
  # The failed job failed twice at the commit before, the second time alone, in
  # a run that the build cop had stopped.
  CREATED = BuildCopClock::CREATED

  def test_reverts_nothing_when_the_job_failed_again_there
    failed_again_at(BuildCopClock::LATELY)

    assert_equal [["report", BROKE.sha, "2"], []], [outputs, taken]
  end

  def test_says_that_it_fails_there_too
    failed_again_at(BuildCopClock::LATELY)

    assert_includes decision.summary, "fails test too in CI run [9](#{PAGE}/9), so the failure isn't"
  end

  def test_looks_again_at_that_job_alone
    failed_again_at(CREATED + 700)

    assert_equal [FakeCIAttempts::JobRerun.new(8)], taken
  end

  def test_doesnt_count_a_failure_that_the_newest_attempt_carried_over_twice
    # GitHub reran another job, and gave the job that failed another ID.
    failed_again_at(JobTimes::ENDED)
    answer_attempts { |run, _attempt| HeldCI::Ended.new([JobTimes.numbered(JobTimes::ENDED, 8)], []) if run == TRY }

    assert_equal ["rerun", "", "9"], outputs
  end

  private

  def failed_again_at(ended)
    before([2, "cancelled"], red: [JobTimes.numbered(ended, 8), Cutter::BuildCop::RedJob.new("windows", :canceled)],
                             passed: [])
  end
end
