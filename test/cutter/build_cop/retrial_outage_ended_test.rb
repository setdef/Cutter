# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialOutageEndedTest < RetrialTestCase
  # The commit's job ran for 30 minutes. An outage failed one of its tests in
  # the 5th minute and ended in the 10th. The try's job, behind a long build,
  # began in the 29th minute, when nothing was wrong any more.
  MINUTE = 60
  START = BuildCopClock::CREATED + (10 * MINUTE)

  def test_doesnt_revert_for_an_outage_that_ended_before_the_other_job_began
    before([1, "success"], passed: [JobTimes.passed("test", START + (29 * MINUTE))])
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", :failed, START + (30 * MINUTE), START)], TRY => [] })

    refute_equal ["revert", BROKE.sha, "2"], outputs
  end
end
