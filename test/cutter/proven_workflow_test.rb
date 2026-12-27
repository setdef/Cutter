# frozen_string_literal: true

require "test_helper"
require "yaml"
require "cutter/proving_run"

class ProvenWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/proven.yml", __dir__)).freeze
  JOB = WORKFLOW.fetch("jobs").fetch("proven")
  STEP = JOB.fetch("steps").find { it["name"] == "Proven" }

  def test_asks_to_read_contents_and_runs_and_no_more
    assert_equal [{}, { "contents" => "read", "actions" => "read" }],
                 [WORKFLOW.fetch("permissions"), JOB.fetch("permissions")]
  end

  def test_takes_no_input
    refute WORKFLOW.fetch(true).fetch("workflow_call").key?("inputs")
  end

  def test_gives_the_steps_outputs_to_its_caller
    outputs = WORKFLOW.dig(true, "workflow_call", "outputs").transform_values { it["value"] }

    assert_equal [handed("jobs.proven"), handed("steps.proven")], [outputs, JOB.fetch("outputs")]
  end

  def test_names_the_callers_workflow
    assert_equal "${{ github.workflow_ref }}", STEP.fetch("env").fetch("CUTTER_WORKFLOW_REF")
  end

  def test_names_the_default_branch_whose_settings_a_release_line_goes_by
    assert_equal "${{ github.event.repository.default_branch }}", STEP.fetch("env").fetch("CUTTER_DEFAULT_BRANCH")
  end

  def test_waits_for_the_parents_run_within_the_jobs_time
    assert_operator JOB.fetch("timeout-minutes") * 60, :>, Cutter::ProvingRun::LIMIT
  end

  def test_hands_the_token_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s' \"$CUTTER_GITHUB_TOKEN\" | env -u CUTTER_GITHUB_TOKEN ruby cutter/exe/proven",
                 STEP.fetch("run")
  end

  private

  def handed(source) = %w[proven run-id kind].to_h { [it, "${{ #{source}.outputs.#{it} }}"] }
end
