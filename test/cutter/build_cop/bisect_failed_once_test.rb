# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectFailedOnceTest < BisectTestCase
  # At SECOND, a flaky `build` failed first, so GitHub skipped `test`, which
  # needs it. In the rerun, `build` passed, and `test` ran there for the first
  # time, and failed.
  FIRST_ATTEMPT = HeldCI::Ended.new(JobTimes.first([Cutter::BuildCop::RedJob.new("build")]), [])

  def initialize(name)
    super
    failing(SECOND)
    asked = github.method(:attempt_jobs)
    github.define_singleton_method(:attempt_jobs) do |*attempt|
      attempt == [10, 1] ? FIRST_ATTEMPT : asked.call(*attempt)
    end
  end

  def test_runs_a_job_again_that_failed_once_in_a_trial
    assert_equal ["rerun", "", "10"], outputs
  end
end
