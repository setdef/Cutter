# frozen_string_literal: true

require "support/bisect_test_case"

class SkippedTestCase < BisectTestCase
  # Trunk's CI ran `test` on PASSED, where it passed. GitHub skipped it on
  # THIRD, whose run passed, and it failed twice on BROKE, the one commit after
  # that.
  SKIPPED = 5
  LINT = Cutter::BuildCop::RedJob.new("lint")

  def initialize(name)
    super
    hold(runs: [RUNS.first, ci_run(SKIPPED, THIRD, "success"), RUNS.last], passed: { SKIPPED => ["lint"] })
  end

  private

  def hold_passed(passed) = hold(passed: { **held.fetch(:passed), **passed })

  def never_ran = hold_passed(1 => ["lint"])
end
