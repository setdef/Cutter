# frozen_string_literal: true

require "test_helper"
require "support/carry_per_push_test_case"
require "support/refused_per_push"

class CarryStepPerPushTest < CarryPerPushTestCase
  CARRIED = "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n"

  def test_starts_both_workflows_on_a_line_it_carried_onto_and_says_so
    assert_equal [[0, "#{CARRIED}Started per-push.yml on release/1.0.\n"], BOTH], [published, github.requests]
  end

  def test_closes_the_lines_issue_about_the_per_push_workflow
    published

    assert_equal [[], ["carry release/1.0", "release per-push release/1.0"]], desk.settled
  end

  def test_starts_neither_after_a_push_with_the_apps_token
    hold(differing: true, apps: [:app])
    @clones = FakeLineClones.new(fixes: [CarrierFixtures::ROUNDS], push: :workflows)
    published

    assert_empty github.requests
  end

  def test_carries_and_starts_ci_when_github_refuses_the_per_push_workflow
    @github = RefusedPerPush.answer(FakeLines, 422, **HELD)
    status, summary = published

    assert_equal [0, BOTH.take(1)], [status, github.requests]
    assert_includes summary, "#{CARRIED}per-push.yml did not start on release/1.0: GitHub answered 422"
    assert_equal [["Cutter can't start the per-push workflow on `release/1.0`"], ["carry release/1.0"]], desk.settled
  end
end
