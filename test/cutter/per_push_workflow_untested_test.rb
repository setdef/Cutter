# frozen_string_literal: true

require "test_helper"
require "support/per_push_workflow_test_case"
require "support/ran_workflow"

class PerPushWorkflowUntestedTest < PerPushWorkflowTestCase
  TIP = "a" * 40

  def test_starts_the_workflow_on_a_tip_with_no_run
    start

    assert_equal [:runs_of, STARTED], github.requests
  end

  def test_starts_nothing_on_a_tip_that_has_a_run
    ran("push")

    assert_equal [[], [:runs_of]], [start, github.requests]
  end

  def test_starts_the_workflow_on_a_tip_with_a_run_of_a_pull_request_alone
    ran("pull_request")
    start

    assert_includes github.requests, STARTED
  end

  def test_asks_nothing_without_a_workflow
    Cutter::PerPushWorkflow.new("", github).start_untested("trunk", TIP)

    assert_empty github.requests
  end

  private

  def ran(event) = @github = FakeGitHub.new(runs: { TIP => [RanWorkflow.by(event)] })

  def start = workflow.start_untested("trunk", TIP)
end
