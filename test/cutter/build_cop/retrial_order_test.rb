# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialOrderTest < RetrialTestCase
  def test_reverts_when_the_commit_before_passed_while_the_commit_failed
    before([1, "success"], passed: [JobTimes.passed_after(-1)])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_runs_the_commit_again_when_the_commit_before_passed_only_after_it_failed
    before([1, "success"], passed: [JobTimes.passed_after(0)])

    assert_equal [["rerun", "", "2"], [FakeCI::Rerun.new(2)]], [outputs, taken]
  end

  def test_says_why_it_runs_the_commit_again
    before([1, "success"], passed: [JobTimes.passed_after(60)])

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, but the commit before it, " \
                 "#{PASSED.short}, then passed test in CI run [9](#{PAGE}/9), so the failure may have ended. The " \
                 "build cop runs the failed jobs again, to see whether they still fail.", decision.summary
  end

  def test_blames_nothing_on_a_job_with_no_time
    before([1, "success"], passed: [Cutter::BuildCop::PassedJob.new("test", nil)])

    assert_equal "rerun", decision.action
  end
end
