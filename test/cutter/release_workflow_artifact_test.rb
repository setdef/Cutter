# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowArtifactTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze
  INPUT = WORKFLOW.fetch(true).fetch("workflow_call").fetch("inputs").fetch("artifact")
  STEPS = WORKFLOW.fetch("jobs").fetch("release").fetch("steps").to_h { [it["name"], it] }
  DOWNLOAD = STEPS.fetch("Download the artifact").freeze
  GIVEN = DOWNLOAD.fetch("with").freeze

  def test_takes_an_artifact_input_that_a_caller_may_leave_out
    assert_equal [false, "string", ""], INPUT.values_at("required", "type", "default")
  end

  def test_downloads_an_artifact_only_for_a_run_that_names_one
    assert_match(/\) && inputs\.artifact != ''\z/, DOWNLOAD.fetch("if"))
  end

  def test_gives_the_action_a_pattern_which_may_match_no_artifact
    assert_equal "${{ inputs.artifact }}", GIVEN["pattern"]
  end

  def test_gives_the_action_a_name_only_on_a_condition
    assert_match(/\A\$\{\{ \(.+\) && inputs\.artifact \|\| '' \}\}\z/, GIVEN.fetch("name"))
  end

  def test_gives_the_action_a_name_that_holds_a_character_a_pattern_reads_otherwise
    %w[* ? \[ { ( \\].each { assert_includes GIVEN.fetch("name"), "contains(inputs.artifact, '#{it}')" }
  end

  def test_gives_the_action_a_name_that_starts_with_a_character_a_pattern_reads_otherwise
    %w[! #].each { assert_includes GIVEN.fetch("name"), "startsWith(inputs.artifact, '#{it}')" }
  end
end
