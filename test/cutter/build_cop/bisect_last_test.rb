# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectLastTest < BisectTestCase
  # Every commit but BROKE, the last, passed when it was tried, after BROKE had
  # failed on trunk.

  def initialize(name)
    super
    [SECOND, THIRD].each { passing(it) }
  end

  def test_reverts_the_last_commit_at_the_first_failure_of_its_trial
    tried_with(BROKE, [1, "failure"])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_runs_that_trial_alone_again_when_it_started_before_the_commit_before_passed
    tried_with(BROKE, [1, "failure"])
    hold(passed: { 11 => [JobTimes.passed_after(60)] })

    assert_equal [FakeCI::Rerun.new(12)], taken
  end
end
