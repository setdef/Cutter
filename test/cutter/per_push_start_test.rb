# frozen_string_literal: true

require "test_helper"
require "support/per_push_workflow_test_case"
require "support/refused_per_push"

class PerPushStartTest < PerPushWorkflowTestCase
  TITLE = "Cutter can't start the per-push workflow on `trunk`"

  def test_clears_the_branchs_issue_once_a_start_works
    assert_equal [[], ["release per-push trunk"]], told
  end

  def test_leaves_an_issue_for_a_start_that_github_refuses_in_every_run
    refuse(422)

    assert_equal [[TITLE], []], told
  end

  def test_leaves_no_issue_for_a_start_that_a_later_run_may_make
    refuse(503)

    assert_equal [[], []], told
  end

  def test_says_in_the_issue_what_happened_and_what_to_change
    refuse(422)
    body = start.concerns.first.body("The run")

    assert_includes body, "per-push.yml did not start on trunk: GitHub answered 422 to POST /dispatches; the build " \
                          "cop judges the next push there by the CI workflow's runs\n"
    assert_includes body, "Give `per-push.yml` a `workflow_dispatch` trigger on `trunk`"
  end

  private

  def refuse(status) = @github = RefusedPerPush.answer(FakeGitHub, status)

  def start = workflow.start("trunk").first

  def told = [start.concerns.map(&:title), start.cleared]
end
