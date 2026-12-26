# frozen_string_literal: true

require "support/failed_runs"
require "support/retrial_test_case"

class NeverStartedTestCase < RetrialTestCase
  # GitHub can't start CI at the commit before, which passed, as when the
  # repository of a workflow that CI calls is down. It refuses to rerun a run
  # that never started.
  NOW = BuildCopClock::NOW
  HOUR = 3600
  AGE = Cutter::BuildCop::RunnerWait::AGE

  private

  def never_started(*times)
    tries = FailedRuns.new(PASSED, 1)
    trying(times.each_with_index.map { |created, index| tries.at(created, 9 + index) })
    hold(runs: [FailedRuns.new(BROKE, 2).at(times.first, 2), RUNS.last])
  end

  def trying(runs)
    # No job ran in them.
    @tried = { BRANCH => runs.reverse }
    hold(passed: runs.to_h { [it.id, []] })
  end
end
