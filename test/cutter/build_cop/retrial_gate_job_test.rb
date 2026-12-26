# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialGateJobTest < RetrialTestCase
  # `gate` needs `test` and runs `if: always()`, so both failed at the commit.
  # Both had passed at the commit before, before that. GitHub runs only the
  # jobs that need a job again with it, so `gate` alone would pass on the
  # result `test` had then.

  def test_runs_the_job_again_that_the_others_wait_for
    early = [JobTimes.passed("gate", JobTimes::STARTED - 60, 6), JobTimes.passed("test", JobTimes::STARTED - 200, 5)]
    before([1, "success"], passed: early)
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("gate")])

    assert_includes taken, FakeCIAttempts::JobRerun.new(5)
  end
end
