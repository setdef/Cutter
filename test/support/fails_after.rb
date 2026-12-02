# frozen_string_literal: true

require "support/build_cop_test_case"

module FailsAfter
  PASSED = BuildCopTestCase::PASSED
  RUNS = BuildCopTestCase::RUNS

  private

  def fail_after(*commits) = hold(trunk: [PASSED, *commits], runs: [again(2, commits.last, "failure"), RUNS.last])
end
