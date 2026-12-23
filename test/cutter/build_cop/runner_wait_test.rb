# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopRunnerWaitTest < BuildCopTestCase
  BUILD = Cutter::BuildCop::RedJob.new("build (macos)", runner: false)
  DAY = 24 * 3600

  def test_runs_the_jobs_again_however_many_attempts_a_run_a_day_old_has_had
    stranded(attempts: 20, age: DAY - 1)

    assert_equal ["rerun", "", "2"], outputs
  end

  def test_reports_the_run_once_it_is_a_day_old
    stranded(attempts: 2, age: DAY)

    assert_equal ["report", "", "2"], outputs
  end

  def test_runs_the_jobs_again_up_to_githubs_fiftieth_rerun
    stranded(attempts: 50, age: 60)

    assert_equal "rerun", decision.action
  end

  def test_reports_the_run_once_github_allows_no_more_reruns
    stranded(attempts: 51, age: 60)

    assert_equal "report", decision.action
  end

  def test_runs_the_jobs_again_when_every_rerun_was_canceled_before_a_runner_took_it
    run = attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, "cancelled"))
    canceled = Cutter::BuildCop::Attempt.new(2, "cancelled")
    first = Cutter::BuildCop::Attempt.new(1, "failure")
    hold(runs: [run, ci_run(1, PASSED, "success")], attempts: { [2, 2] => canceled, [2, 1] => first },
         jobs: { 2 => [BUILD] })

    assert_equal "rerun", decision.action
  end

  private

  def stranded(attempts:, age:)
    run = Cutter::BuildCop::CIRun.new(id: 2, commit: BROKE.sha, url: "#{PAGE}/2", created: BuildCopClock::NOW - age,
                                      attempt: Cutter::BuildCop::Attempt.new(attempts, "failure"))
    hold(runs: [run, ci_run(1, PASSED, "success")], jobs: { 2 => [BUILD] })
  end
end
