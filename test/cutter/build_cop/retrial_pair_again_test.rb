# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialPairAgainTest < RetrialTestCase
  # GitHub canceled the first rerun of the commit's failed jobs, as it does one
  # that waits behind a newer push. The try that started beside it has ended.

  def initialize(name)
    super
    hold(runs: [again(2, BROKE, "cancelled"), RUNS.last],
         attempts: { [2, 1] => Cutter::BuildCop::Attempt.new(1, "failure") })
  end

  def test_runs_the_job_that_passed_again_beside_the_next_rerun
    before([1, "success"], passed: [JobTimes.passed("test", JobTimes::STARTED, 5)])

    assert_equal [FakeCIAttempts::JobRerun.new(5), FakeCI::Rerun.new(2)], taken
  end

  def test_runs_the_failed_jobs_again_beside_it_when_the_commit_before_failed
    before([1, "failure"], red: [TEST], passed: [])

    assert_equal [FakeCI::Rerun.new(TRY), FakeCI::Rerun.new(2)], taken
  end

  def test_says_that_it_runs_the_failed_jobs_there_again
    before([1, "failure"], red: [TEST], passed: [])

    assert_includes decision.summary, "it runs the failed jobs again at the commit before, #{PASSED.short}, in CI " \
                                      "run [9](#{PAGE}/9)."
  end
end
