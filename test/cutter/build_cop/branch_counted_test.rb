# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopBranchCountedTest < BuildCopTestCase
  LATER = commit("reads TSV")

  def test_passes_over_a_canceled_run_to_the_failed_one_before_it
    after_canceled(*RUNS)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_passes_over_a_canceled_run_to_the_passing_one_before_it
    after_canceled(RUNS.last)

    assert_equal "none", decision.action
  end

  def test_passes_over_a_run_still_in_progress
    hold(runs: [ci_run(3, LATER, nil), *RUNS])

    assert_equal "2", decision.run
  end

  def test_counts_a_run_that_timed_out_as_failed
    hold(runs: [again(2, BROKE, "timed_out"), RUNS.last])

    assert_equal "revert", decision.action
  end

  private

  def after_canceled(*runs) = hold(runs: [ci_run(3, LATER, "cancelled"), *runs])
end
