# frozen_string_literal: true

require "test_helper"
require "support/workflow_script"
require "yaml"

class ReleaseWorkflowLeftTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze
  STEPS = WORKFLOW.fetch("jobs").fetch("release").fetch("steps")
  LEFT = WorkflowScript.new(STEPS.find { it["name"] == "Leave the rest to the build cop" })

  def test_leaves_a_branchs_run_to_the_build_cop
    assert_equal ["::error::GitHub failed, so the build cop runs this job again\n", 1],
                 LEFT.run({ "GITHUB_REF_TYPE" => "branch" })
  end

  def test_asks_a_person_to_run_the_job_of_a_tags_run_again
    assert_equal ["::error::GitHub failed, so run the release job again\n", 1],
                 LEFT.run({ "GITHUB_REF_TYPE" => "tag" })
  end
end
