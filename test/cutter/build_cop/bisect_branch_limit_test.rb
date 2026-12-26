# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectBranchLimitTest < BisectTestCase
  # GitHub canceled the third attempt of the branch's run, whose second failed.
  LATE = [JobTimes.passed_after(60)].freeze

  def initialize(name)
    super
    hold(runs: [attempted(2, BROKE, Cutter::BuildCop::Attempt.new(3, "cancelled")), RUNS.last],
         attempts: { [2, 2] => Cutter::BuildCop::Attempt.new(2, "failure") })
  end

  def test_leaves_the_branchs_run_alone_once_its_third_attempt_was_canceled
    first_apart

    assert_equal [FakeCI::Rerun.new(11)], taken.grep(FakeCI::Rerun)
  end

  def test_runs_the_branch_again_no_more_when_every_commit_passes_and_its_third_attempt_was_canceled
    every_commit_passes

    assert_equal [["report", "", "2"], []], [outputs, taken]
  end

  def test_says_that_it_cant_tell_whether_the_failure_ended
    every_commit_passes

    assert_includes decision.summary, "not even the last, #{BROKE.short}, and since then GitHub canceled each rerun " \
                                      "on trunk, so the build cop can't tell whether the failure has ended"
  end

  private

  def first_apart
    [SECOND, FIRST].each { failing(it) }
    passing(PARENT)
    hold(passed: { 12 => LATE })
  end

  def every_commit_passes
    [SECOND, THIRD, BROKE].each { passing(it) }
    hold(passed: { 12 => LATE })
  end
end
