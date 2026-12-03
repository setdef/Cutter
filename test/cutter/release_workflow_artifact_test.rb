# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowArtifactTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze
  INPUT = WORKFLOW.fetch(true).fetch("workflow_call").fetch("inputs").fetch("artifact")
  STEPS = WORKFLOW.fetch("jobs").fetch("release").fetch("steps").to_h { [it["name"], it] }

  def test_takes_an_artifact_input_that_a_caller_may_leave_out
    assert_equal [false, "string", ""], INPUT.values_at("required", "type", "default")
  end

  def test_downloads_an_artifact_only_for_a_run_that_names_one
    assert_match(/\) && inputs\.artifact != ''\z/, STEPS.fetch("Download the artifact").fetch("if"))
  end
end
