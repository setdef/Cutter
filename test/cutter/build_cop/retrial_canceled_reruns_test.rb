# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialCanceledRerunsTest < RetrialTestCase
  def initialize(name)
    # The commit before passed only after the commit failed, and GitHub canceled
    # each later rerun of the commit's failed jobs.
    super
    before([1, "success"], passed: [JobTimes.passed_after(60)])
  end

  def test_stops_running_the_commit_again_once_its_third_attempt_was_canceled
    canceled_reruns(Cutter::BuildCop::Reruns::ATTEMPTS)

    assert_equal ["report", BROKE.sha, "2"], outputs
  end

  def test_stops_at_githubs_limit_too
    canceled_reruns(Cutter::BuildCop::RunnerWait::RERUNS + 1)

    assert_equal "report", decision.action
  end

  private

  def canceled_reruns(last)
    # The commit failed in its second attempt, and each later one was canceled.
    hold(runs: [attempted(2, BROKE, Cutter::BuildCop::Attempt.new(last, "cancelled")), RUNS.last],
         attempts: (2...last).to_h { [[2, it], Cutter::BuildCop::Attempt.new(it, it == 2 ? "failure" : "cancelled")] })
  end
end
