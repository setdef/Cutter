# frozen_string_literal: true

require "test_helper"
require "yaml"

class RubyGemsWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/rubygems.yml", __dir__)).freeze
  CALL = WORKFLOW.fetch(true).fetch("workflow_call")
  JOB = WORKFLOW.fetch("jobs").fetch("rubygems")
  PUSH = JOB.fetch("steps").find { it["name"] == "Push to RubyGems.org" }

  def test_asks_for_the_id_token_and_no_more_than_it_needs
    assert_equal [{}, { "contents" => "read", "id-token" => "write", "issues" => "write" }],
                 [WORKFLOW.fetch("permissions"), JOB.fetch("permissions")]
  end

  def test_takes_the_release_workflows_releases_which_a_caller_must_give
    assert_equal [true, "string"], CALL.fetch("inputs").fetch("releases").values_at("required", "type")
  end

  def test_names_the_environment_a_caller_gives_and_creates_no_deployment_for_it
    assert_equal [{ "name" => "${{ inputs.environment }}", "deployment" => false }, ""],
                 [JOB.fetch("environment"), CALL.fetch("inputs").fetch("environment").fetch("default")]
  end

  def test_pushes_to_rubygems_and_files_issues
    assert_equal ["${{ inputs.releases }}", "https://rubygems.org", "true"],
                 PUSH.fetch("env").values_at("CUTTER_RELEASES", "CUTTER_RUBYGEMS_URL", "CUTTER_ISSUES")
  end

  def test_hands_both_tokens_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$ACTIONS_ID_TOKEN_REQUEST_TOKEN\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u ACTIONS_ID_TOKEN_REQUEST_TOKEN ruby cutter/exe/rubygems",
                 PUSH.fetch("run")
  end
end
