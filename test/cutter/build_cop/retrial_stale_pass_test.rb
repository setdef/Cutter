# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialStalePassTest < RetrialTestCase
  # BROKE broke trunk, the build cop tried PASSED, and BROKE was reverted. NEXT
  # came at once, so one run tests all three, and PASSED is still the last pass.
  REVERT = commit("undo", "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")
  NEXT = commit("reads XML")
  HOUR = 3600
  RED = BuildCopClock::NOW - HOUR

  def initialize(name)
    super
    red = Cutter::BuildCop::CIRun.new(id: 2, commit: NEXT.sha, attempt: Cutter::BuildCop::Attempt.new(2, "failure"),
                                      url: "#{PAGE}/2", created: RED)
    before([1, "success"], passed: [Cutter::BuildCop::PassedJob.new("test", RED - (5 * HOUR))])
    hold(trunk: [PASSED, BROKE, REVERT, NEXT], runs: [red, RUNS.last])
    hold_jobs(2 => [JobTimes.red(RED + 600)])
  end

  def test_doesnt_blame_a_commit_by_a_try_older_than_the_run_that_failed
    assert_equal ["rerun", "", "2"], outputs
  end

  def test_starts_another_try_in_place_of_one_from_before_the_branch_went_red
    old = Cutter::BuildCop::CIRun.new(id: TRY, commit: PASSED.sha, attempt: Cutter::BuildCop::Attempt.new(1, "success"),
                                      url: "#{PAGE}/9", created: RED - 1)
    @tried = { BRANCH => [old] }

    assert_equal [*STARTED, FakeCI::Rerun.new(2)], taken
  end
end
