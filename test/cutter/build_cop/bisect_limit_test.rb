# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectLimitTest < BisectTestCase
  # GitHub canceled the third attempt of a trial's run, whose second failed.
  LATE = [JobTimes.passed_after(60)].freeze

  def test_reports_the_commit_whose_rerun_beside_its_parents_was_canceled
    failing(SECOND)
    canceled_beside(FIRST, 11)
    passing(PARENT)
    hold(passed: { 12 => LATE })

    assert_match(/\A\*\*trunk.* can't tell whether the failure is #{FIRST.short}'s, and reverts/, decision.summary)
  end

  def test_runs_no_commit_beside_a_try_once_its_third_attempt_was_canceled
    canceled_beside(SECOND, 10)

    assert_empty taken.grep(FakeCI::Rerun)
  end

  def test_tries_the_parent_alone_once_the_commits_third_attempt_was_canceled
    failing(SECOND)
    canceled_beside(FIRST, 11)

    assert_equal starts.of(PARENT), taken
  end

  private

  def canceled_beside(commit, id)
    tried_with(commit, [3, "cancelled"])
    hold(attempts: { [id, 2] => Cutter::BuildCop::Attempt.new(2, "failure") })
  end
end
