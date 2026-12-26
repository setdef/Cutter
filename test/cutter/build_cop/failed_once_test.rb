# frozen_string_literal: true

require "test_helper"
require "support/refused_try"
require "support/retrial_test_case"

class BuildCopFailedOnceTest < RetrialTestCase
  include RefusedTry

  # `deploy` needs `test`, which failed first and then passed, so `deploy` ran
  # for the first time in the run's newest attempt, and failed once.
  DEPLOY = Cutter::BuildCop::RedJob.new("deploy")
  FAILED_TEST = HeldCI::Ended.new(JobTimes.first([TEST]), [])

  def initialize(name)
    super
    never_tried
    hold(jobs: { 2 => [DEPLOY] })
  end

  def test_only_runs_the_failed_jobs_again
    deployed_in(2)

    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_doesnt_revert_where_github_would_refuse_the_try
    refuse(:create_branch)
    deployed_in(2)
    taken

    assert_equal ["rerun", "", "2"], outputs
  end

  def test_runs_them_again_however_many_attempts_the_other_job_took
    before([3, "success"], passed: %w[test lint])
    hold(jobs: { 2 => [DEPLOY], TRY => [] },
         runs: [attempted(2, BROKE, Cutter::BuildCop::Attempt.new(4, "failure")), RUNS.last])
    deployed_in(4)

    assert_equal ["rerun", "", "2"], outputs
  end

  private

  def deployed_in(newest) = answer_attempts { |run, attempt| FAILED_TEST if run == 2 && attempt < newest }
end
