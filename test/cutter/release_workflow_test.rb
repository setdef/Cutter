# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze
  CALL = WORKFLOW.fetch(true).fetch("workflow_call")
  JOB = WORKFLOW.fetch("jobs").fetch("release")
  # The steps that run Cutter's Ruby, by their names.
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }

  def test_takes_the_build_cops_app_inputs_which_a_caller_may_leave_out
    inputs = CALL.fetch("inputs").values_at("app-id", "app-environment")
                 .map { it.values_at("required", "type", "default") }

    assert_equal [[false, "string", ""]] * 2, inputs
  end

  def test_takes_an_apps_private_key_as_a_secret_a_caller_may_leave_out
    assert_equal({ "required" => false }, CALL.fetch("secrets").fetch("app-private-key").except("description"))
  end

  def test_the_release_job_names_that_environment_and_creates_no_deployment_for_it
    assert_equal({ "name" => "${{ inputs.app-environment }}", "deployment" => false }, JOB.fetch("environment"))
  end

  def test_hands_the_token_and_the_key_to_the_record_step_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_APP_PRIVATE_KEY\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u CUTTER_APP_PRIVATE_KEY ruby cutter/exe/record",
                 STEPS.fetch("Record the release").fetch("run")
  end

  def test_hands_the_record_step_the_release_that_the_release_step_found_unfinished
    env = STEPS.fetch("Record the release").fetch("env")

    assert_equal ["${{ steps.release.outputs.record-tag }}", "${{ steps.release.outputs.record-commit }}"],
                 env.values_at("CUTTER_RECORD_TAG", "CUTTER_RECORD_COMMIT")
  end

  def test_gives_the_release_step_neither_the_app_nor_its_key
    refute_match(/APP/, STEPS.fetch("Release").fetch("env").keys.join(" "))
  end
end
