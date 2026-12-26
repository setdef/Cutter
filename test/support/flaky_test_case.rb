# frozen_string_literal: true

require "support/retrial_test_case"

class FlakyTestCase < RetrialTestCase
  # The commit's run passed when it ran again, so its failure was flaky.
  RERUN_PASSED = again(2, BROKE, "success")

  def initialize(name)
    super
    hold(runs: [RERUN_PASSED, RUNS.last], branches: [BRANCH],
         attempts: { [2, 1] => Cutter::BuildCop::Attempt.new(1, "failure") })
    before([1, nil])
  end
end
