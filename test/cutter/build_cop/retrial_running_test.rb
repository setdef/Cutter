# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialRunningTest < RetrialTestCase
  def test_waits_for_the_try_of_the_commit_before
    before([1, nil], passed: [])

    assert_equal ["none", "**trunk**: CI run [2](#{PAGE}/2) failed again, and #{BROKE.short} is the only commit it " \
                          "tested since the last passing run. To tell whether the failure began outside the " \
                          "repository, the build cop waits for CI run [9](#{PAGE}/9), on `#{BRANCH}`, which tests " \
                          "#{PASSED.short}."], [decision.action, decision.summary]
  end

  def test_reverts_as_soon_as_the_failed_job_passes_there
    before([1, nil], passed: ["test"])

    assert_equal "revert", decision.action
  end

  def test_stops_the_try_and_deletes_its_branch_after_the_revert
    before([1, nil], passed: ["test"])
    hold(branches: [BRANCH])

    assert_equal [FakeCI::Started.new("ci.yml", "trunk"), FakeCI::Canceled.new(TRY), FakeCI::Deleted.new(BRANCH)], taken
  end

  def test_runs_the_commit_before_again_before_it_believes_a_failure
    before([1, "failure"], red: [TEST])

    assert_equal [["rerun", "", "9"], [FakeCI::Rerun.new(TRY)]], [outputs, taken]
  end
end
