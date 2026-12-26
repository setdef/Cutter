# frozen_string_literal: true

require "test_helper"
require "support/canceled_reruns"
require "support/retrial_test_case"

class BuildCopRetrialCanceledRerunsTest < RetrialTestCase
  def initialize(name)
    # The commit before passed only after the commit failed, and GitHub canceled
    # each later rerun of the commit's failed jobs.
    super
    before([1, "success"], passed: [JobTimes.passed_after(60)])
  end

  def test_stops_running_the_commit_again_once_two_reruns_in_a_row_were_canceled
    canceled_reruns(4)

    assert_equal ["report", BROKE.sha, "2"], outputs
  end

  def test_says_why_it_stops
    canceled_reruns(4)

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, but the commit before it, " \
                 "#{PASSED.short}, passed test in CI run [9](#{PAGE}/9) only after the failure. GitHub canceled each " \
                 "rerun since that would show whether the failure is #{BROKE.short}'s, so the build cop reverts " \
                 "nothing. trunk stays red until a person fixes it.", decision.summary
  end

  def test_leaves_the_branch_to_a_person_and_deletes_the_trys_branch
    hold(branches: [BRANCH])
    canceled_reruns(4)

    assert_equal [true, [FakeCI::Deleted.new(BRANCH)]], [decision.stops?, taken]
  end

  def test_runs_the_commit_again_after_one_canceled_rerun
    canceled_reruns(3)

    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_stops_at_githubs_limit_too
    canceled_reruns(Cutter::BuildCop::RunnerWait::RERUNS + 1)

    assert_equal "report", decision.action
  end

  private

  def canceled_reruns(last)
    # The commit failed in its second attempt, and each later one was canceled.
    hold(runs: [attempted(2, BROKE, Cutter::BuildCop::Attempt.new(last, "cancelled")), RUNS.last],
         attempts: CanceledReruns.of(2, last))
  end
end
