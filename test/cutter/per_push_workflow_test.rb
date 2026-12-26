# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "cutter/step_env"
require "support/per_push_workflow_test_case"

class PerPushWorkflowTest < PerPushWorkflowTestCase
  RUN = { "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/heads/trunk" }.freeze

  def test_starts_the_workflow_under_the_build_cops_key
    named("per-push.yml").start("trunk")

    assert_equal [STARTED], github.requests
  end

  def test_starts_nothing_for_a_project_that_names_none
    assert_equal [[], []], [of({}).start("trunk"), github.requests]
  end

  def test_starts_nothing_for_a_project_that_names_its_ci_workflow
    assert_equal [[], []], [named("ci.yml").start("trunk"), github.requests]
  end

  private

  def named(file) = of("build-cop" => { "per-push-workflow" => file })

  def of(settings) = Cutter::PerPushWorkflow.of(Cutter::StepEnv.new(RUN, Cutter::FileSettings.new(settings)), github)
end
