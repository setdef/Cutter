# frozen_string_literal: true

require "test_helper"
require "support/version_outputs"
require "yaml"

class CutWorkflowTest < Minitest::Test
  FOLDER = File.expand_path("../../.github/workflows", __dir__)
  CALL = YAML.safe_load_file(File.join(FOLDER, "cut.yml")).fetch(true).fetch("workflow_call").freeze
  JOB = YAML.safe_load_file(File.join(FOLDER, "cut.yml")).fetch("jobs").fetch("cut").freeze
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }.freeze
  VERSION = YAML.safe_load_file(File.join(FOLDER, "version.yml")).fetch("jobs").fetch("version").fetch("steps").freeze

  def test_takes_no_input
    refute_includes CALL, "inputs"
  end

  def test_hands_the_token_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s' \"$CUTTER_GITHUB_TOKEN\" | env -u CUTTER_GITHUB_TOKEN ruby cutter/exe/cut",
                 STEPS.fetch("Cut").fetch("run")
  end

  def test_keeps_its_record_where_the_release_job_looks_for_the_version_workflows
    kept = STEPS.fetch("Keep the cut for the release job")
    other = VERSION.find { it["name"] == "Keep the version for the release job" }

    assert_equal other.except("name"), kept.except("name")
    assert_equal kept.dig("with", "path"), STEPS.fetch("Cut").dig("env", "CUTTER_VERSION_RECORD")
  end

  def test_gives_the_cut_steps_outputs_to_its_caller
    given = [JOB.fetch("outputs"), CALL.fetch("outputs").transform_values { it["value"] }]

    assert_equal(%w[steps.cut jobs.cut].map { |source| VersionOutputs.from(source) }, given)
  end

  def test_asks_for_the_permission_to_write_contents_and_no_other
    assert_equal({ "contents" => "write" }, JOB.fetch("permissions"))
  end
end
