# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopJobsApartTest < BisectTestCase
  # An advisory fails `audit` at every commit, so no run has passed since
  # PASSED. The run of FIRST failed at `audit` alone. The next commit, BROKE,
  # broke `lint` as well, which passed at FIRST and at the commit before it.
  AUDIT = Cutter::BuildCop::RedJob.new("audit", :failed, BuildCopClock::LATELY)
  LINT = Cutter::BuildCop::RedJob.new("lint", :failed, BuildCopClock::LATELY)

  def initialize(name)
    super
    hold(trunk: [PASSED, FIRST, BROKE], runs: [again(2, BROKE, "failure"), again(5, FIRST, "failure"), RUNS.last])
    hold_jobs(2 => [AUDIT, LINT], 5 => [AUDIT])
    [FIRST, PARENT].each { tried_with(it, [2, "failure"], [AUDIT]) }
  end

  def test_reverts_the_commit_that_broke_a_job_while_an_advisory_fails_another
    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_lists_that_job_alone_in_the_reverts_message
    decision

    assert clones.events.first.last.end_with?("\n\n- lint\n")
  end

  def test_counts_the_commits_since_the_newest_run_in_which_the_job_passed
    assert_includes decision.summary, "is the only commit it tested since lint last passed"
  end

  def test_reports_the_advisory_when_no_other_job_failed
    hold_jobs(2 => [AUDIT], 5 => [AUDIT])

    assert_equal ["report", FIRST.sha, "2"], outputs
  end

  def test_finds_the_commit_when_no_run_the_build_cop_reads_has_passed
    hold(runs: held.fetch(:runs).first(2))

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end
end
