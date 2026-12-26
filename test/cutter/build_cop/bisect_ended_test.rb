# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectEndedTest < BisectTestCase
  # Every commit passed when it was tried, the last after the branch's run failed.

  def initialize(name)
    super
    [SECOND, THIRD, BROKE].each { passing(it) }
    hold(passed: { 12 => [Cutter::BuildCop::PassedJob.new("test", JobTimes::ENDED + 60)] })
  end

  def test_runs_the_branchs_failed_jobs_again
    decision.take(live)

    assert_equal [["rerun", "", "2"], [FakeCI::Rerun.new(2)]], [outputs, github.changes]
  end

  def test_runs_them_again_when_github_gives_no_time_for_the_last_pass
    hold(passed: { 12 => [Cutter::BuildCop::PassedJob.new("test", nil)] })

    assert_equal "rerun", decision.action
  end

  def test_says_that_the_failure_may_have_ended
    assert_includes decision.summary, "found none that fails test, not even the last, #{BROKE.short}, so the failure " \
                                      "may have ended. The build cop runs the failed jobs again"
  end
end
