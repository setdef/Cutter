# frozen_string_literal: true

require "test_helper"
require "yaml"
require "cutter/npm/lookout"

class NpmWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/npm.yml", __dir__)).freeze
  INPUTS = WORKFLOW.fetch(true).fetch("workflow_call").fetch("inputs")
  JOB = WORKFLOW.fetch("jobs").fetch("npm")
  STEPS = JOB.fetch("steps").to_h { [it.fetch("name"), it] }.freeze
  PUBLISH = STEPS.fetch("Publish to npm")

  def test_takes_the_releases_and_the_artifact_which_a_caller_must_give
    assert_equal([true, true, false], INPUTS.values_at("releases", "artifact", "environment").map { it["required"] })
  end

  def test_fails_for_no_download_in_a_run_for_a_branch
    downloads = STEPS.values_at("Check out Cutter at the commit the caller pinned", "Install Ruby", "Install Node.js",
                                "Download the npm packages")

    assert_equal((["${{ github.ref_type == 'branch' }}"] * 2) + ([true] * 2), downloads.map { it["continue-on-error"] })
  end

  def test_leaves_room_for_the_publishing_and_a_full_wait_in_each_of_several_layers
    assert_operator JOB.fetch("timeout-minutes") * 60, :>=, (5 * Cutter::Npm::Lookout::LIMIT) + (60 * 60)
  end

  def test_hands_both_tokens_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$ACTIONS_ID_TOKEN_REQUEST_TOKEN\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u ACTIONS_ID_TOKEN_REQUEST_TOKEN ruby cutter/exe/npm",
                 PUBLISH.fetch("run")
  end
end
