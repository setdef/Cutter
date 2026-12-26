# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialOrderTest < RetrialTestCase
  def test_reverts_when_the_commit_before_passed_while_the_commit_failed
    before([1, "success"], passed: [JobTimes.passed_after(-1)])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_runs_both_again_when_the_commit_before_passed_only_after_it_failed
    assert_runs_both_again(JobTimes::ENDED)
  end

  def test_runs_both_again_when_the_commit_before_passed_only_before_it_failed
    assert_runs_both_again(JobTimes::ENDED - (2 * JobTimes::LENGTH))
  end

  def test_waits_while_another_failed_job_may_still_pass_beside_the_commits
    before([1, nil], passed: [JobTimes.passed_after(60)])

    assert_equal "none", decision.action
  end

  def test_says_why_it_runs_both_again
    before([1, "success"], passed: [JobTimes.passed_after(60)])
    short = PASSED.short

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, but the commit before it, " \
                 "#{short}, passed test in CI run [9](#{PAGE}/9) at another time, so the build cop runs its " \
                 "failed jobs again: test. At the same time, to tell whether the failure began outside the " \
                 "repository, it runs test again at the commit before, #{short}, in CI run [9](#{PAGE}/9).",
                 decision.summary
  end

  def test_blames_nothing_on_a_job_with_no_time
    before([1, "success"], passed: [Cutter::BuildCop::PassedJob.new("test", nil)])

    assert_equal "rerun", decision.action
  end

  private

  def assert_runs_both_again(started)
    before([1, "success"], passed: [JobTimes.passed("test", started, 5)])

    assert_equal [["rerun", "", "2"], [FakeCIAttempts::JobRerun.new(5), FakeCI::Rerun.new(2)]], [outputs, taken]
  end
end
