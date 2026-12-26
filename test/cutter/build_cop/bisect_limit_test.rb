# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/canceled_reruns"

class BuildCopBisectLimitTest < BisectTestCase
  # GitHub canceled the last two attempts of a trial's run, whose second failed.
  LATE = [JobTimes.passed_after(60)].freeze

  def test_reports_the_commit_whose_reruns_since_its_parent_passed_were_canceled
    failing(SECOND)
    canceled_beside(FIRST, 11)
    passing(PARENT)
    hold(passed: { 12 => LATE })

    assert_match(/would show whether the failure is #{FIRST.short}'s, so the build cop reverts/, decision.summary)
  end

  def test_runs_no_commit_beside_a_try_once_its_reruns_were_canceled
    canceled_beside(SECOND, 10)

    assert_empty taken.grep(FakeCI::Rerun)
  end

  def test_tries_the_parent_alone_once_the_commits_reruns_were_canceled
    failing(SECOND)
    canceled_beside(FIRST, 11)

    assert_equal starts.of(PARENT), taken
  end

  private

  def canceled_beside(commit, id)
    tried_with(commit, [4, "cancelled"])
    hold(attempts: CanceledReruns.of(id, 4))
  end
end
