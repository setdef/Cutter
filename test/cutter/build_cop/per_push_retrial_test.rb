# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"
require "support/live_hands"

class BuildCopPerPushRetrialTest < PerPushTestCase
  include LiveHands

  BRANCH = "bisect/#{PASSED.sha}".freeze

  def initialize(name)
    super
    pushes(ci_run(12, BROKE, "failure"), ci_run(11, PASSED, "success"))
    @tried = {}
  end

  def test_tries_the_parent_with_the_per_push_workflow_beside_the_rerun
    assert_equal [FakeCI::Created.new(BRANCH, PASSED.sha), FakeCI::Started.new("per-push.yml", BRANCH),
                  FakeCI::Rerun.new(12)], taken
  end

  def test_only_reruns_when_the_parents_run_didnt_pass
    pushes(ci_run(12, BROKE, "failure"), ci_run(11, PASSED, "failure"))
    hold_jobs(11 => [TEST])

    assert_equal [FakeCI::Rerun.new(12)], taken
  end

  def test_only_reruns_when_no_run_came_before
    pushes(ci_run(12, BROKE, "failure"))

    assert_equal [FakeCI::Rerun.new(12)], taken
  end

  def test_reverts_nothing_when_the_parent_fails_again
    pushes(again(12, BROKE, "failure"), ci_run(11, PASSED, "success"))
    @tried = { BRANCH => [again(19, PASSED, "failure")] }
    hold_jobs(19 => [Cutter::BuildCop::RedJob.new("test", :failed, BuildCopClock::LATELY)])

    assert_equal [["report", BROKE.sha, "12"], true],
                 [outputs, decision.summary.include?("fails test too in per-push run [19]")]
  end
end
