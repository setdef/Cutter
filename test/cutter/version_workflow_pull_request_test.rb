# frozen_string_literal: true

require "test_helper"
require "yaml"

class VersionWorkflowPullRequestTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/version.yml", __dir__)).freeze
  STEPS = WORKFLOW.fetch("jobs").fetch("version").fetch("steps").to_h { [it["name"], it] }

  def test_keeps_no_record_where_the_version_step_writes_none
    assert_equal "github.event_name != 'pull_request'", STEPS.fetch("Keep the version for the release job").fetch("if")
  end
end
