# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialPairSkippedTest < RetrialTestCase
  # What keeps the build cop from trying the commit before a red run's.
  LATER = commit("ci")

  def initialize(name)
    super
    failed_once
    never_tried
  end

  def test_only_reruns_a_batch
    hold(trunk: [PASSED, LATER, BROKE])

    assert_only_reruns
  end

  def test_only_reruns_a_run_with_no_pass_before_it
    hold(runs: [ci_run(2, BROKE, "failure")])

    assert_only_reruns
  end

  def test_only_reruns_a_commit_that_a_later_one_reverts
    hold(trunk: [PASSED, BROKE, commit("revert", "revert: x\n\nThis reverts commit #{BROKE.sha}.\n")])

    assert_only_reruns
  end

  private

  def assert_only_reruns = assert_equal([FakeCI::Rerun.new(2)], taken)
end
