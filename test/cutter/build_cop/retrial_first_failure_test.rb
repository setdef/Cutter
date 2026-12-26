# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialFirstFailureTest < RetrialTestCase
  # A flaky job passes when it runs again, so the commit before runs only once
  # the commit has failed twice.

  def initialize(name)
    super
    failed_once
    never_tried
  end

  def test_only_runs_the_failed_jobs_again
    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_only_runs_them_again_after_github_canceled_the_first_rerun
    hold(runs: [again(2, BROKE, "cancelled"), RUNS.last],
         attempts: { [2, 1] => Cutter::BuildCop::Attempt.new(1, "failure") })

    assert_equal [FakeCI::Rerun.new(2)], taken
  end
end
