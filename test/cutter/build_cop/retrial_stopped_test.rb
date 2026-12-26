# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialStoppedTest < RetrialTestCase
  # The commit's failed job failed at the commit before too, in a run whose
  # other jobs the build cop stops. GitHub reruns one job of a run that was
  # canceled, by its ID, and keeps the run `cancelled` however it goes.
  FAILED = JobTimes.numbered(JobTimes::ENDED, 7)
  WINDOWS = Cutter::BuildCop::RedJob.new("windows", :canceled)

  def test_stops_the_other_jobs_there_once_the_failed_job_has_failed
    before([1, nil], red: [FAILED, WINDOWS], passed: [])
    hold(branches: [BRANCH])

    assert_equal [FakeCI::Canceled.new(TRY), FakeCI::Deleted.new(BRANCH)], taken
  end

  def test_lets_them_go_on_while_a_failed_job_has_yet_to_end_there
    before([1, nil], red: [FAILED, WINDOWS], passed: [])
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("windows")])

    assert_empty taken
  end

  def test_runs_that_job_alone_again_in_the_stopped_run
    before([1, "cancelled"], red: [FAILED, WINDOWS], passed: [])

    assert_equal [FakeCIAttempts::JobRerun.new(7)], taken
  end

  def test_names_only_that_job
    before([1, "cancelled"], red: [FAILED, WINDOWS], passed: [])

    assert_equal "**trunk**: CI run [9](#{PAGE}/9) (on `#{BRANCH}`, which tests #{PASSED.short}) failed. A failed " \
                 "job could be flaky, so the build cop runs its failed jobs again: test.", decision.summary
  end

  def test_reverts_when_that_job_passes_there_and_the_commit_fails_after_it
    before([2, "cancelled"], red: [WINDOWS], passed: ["test"])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end
end
