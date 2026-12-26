# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectOrderTest < BisectTestCase
  # The first suspect failed, and then its parent, PARENT, passed.
  LATE = Cutter::BuildCop::PassedJob.new("test", JobTimes::ENDED + 60, nil, id: 4)

  def initialize(name)
    super
    failing(SECOND)
    failing(FIRST)
    passing(PARENT)
    hold(passed: { 12 => [LATE] })
  end

  def test_runs_the_job_the_commit_and_the_branchs_run_again_when_its_parent_passed_only_later
    assert_equal ["rerun", [FakeCIAttempts::JobRerun.new(4), FakeCI::Rerun.new(11), FakeCI::Rerun.new(2)]],
                 [decision.action, taken]
  end

  def test_says_that_the_two_never_ran_at_once
    assert_includes decision.summary, "Bisecting the 4 commits it tested since the last passing run found that " \
                                      "#{FIRST.short} is the first that fails test, but its parent, " \
                                      "#{PARENT.short}, passed test in CI run [12](#{PAGE}/12) at another time, so"
  end

  def test_goes_on_to_later_commits_when_the_commit_then_passes
    hold_jobs(11 => [])
    tried(FIRST, attempted(11, FIRST, Cutter::BuildCop::Attempt.new(3, "success")))
    hold(passed: { 12 => [LATE], 11 => [LATE] })

    assert_equal "rerun", decision.action
  end

  def test_reverts_the_commit_when_it_fails_beside_its_parent
    hold_jobs(11 => [Cutter::BuildCop::RedJob.new("test", :failed, JobTimes::ENDED + 120)])

    assert_equal ["revert", FIRST.sha], [decision.action, decision.commit]
  end
end
