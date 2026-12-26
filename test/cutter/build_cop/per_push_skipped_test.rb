# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"
require "support/live_hands"

class BuildCopPerPushSkippedTest < PerPushTestCase
  include LiveHands

  # The per-push workflow skipped the job on PASSED, the parent of BROKE, and it
  # last passed on BEFORE, the commit before that.
  BRANCH = "bisect/#{PASSED.sha}".freeze

  def initialize(name)
    super
    pushes(again(12, BROKE, "failure"), ci_run(11, PASSED, "success"), ci_run(10, BEFORE, "success"))
    hold(passed: { 11 => ["lint"] })
    @tried = {}
  end

  def test_bisects_with_the_per_push_workflow
    assert_equal [FakeCI::Created.new(BRANCH, PASSED.sha), FakeCI::Started.new("per-push.yml", BRANCH)], taken
  end

  def test_reverts_the_commit_that_broke_the_job
    @tried = { BRANCH => [again(19, PASSED, "failure")], "bisect/#{'0' * 40}" => [ci_run(18, PASSED, "success")] }
    hold_jobs(18 => [], 19 => [TEST])

    assert_equal ["revert", PASSED.sha, "12"], outputs
  end

  def test_reports_a_job_it_has_never_seen_pass
    hold(passed: { 11 => ["lint"], 10 => ["lint"] })

    assert_equal [["report", "", "12"], true], [outputs, decision.summary.include?("never seen its job test pass")]
  end
end
