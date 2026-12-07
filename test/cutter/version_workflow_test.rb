# frozen_string_literal: true

require "test_helper"
require "yaml"

class VersionWorkflowTest < Minitest::Test
  FOLDER = File.expand_path("../../.github/workflows", __dir__)
  WORKFLOW = YAML.safe_load_file(File.join(FOLDER, "version.yml")).freeze
  RELEASE = YAML.safe_load_file(File.join(FOLDER, "release.yml")).freeze
  JOB = WORKFLOW.fetch("jobs").fetch("version")
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }

  def test_takes_the_changelog_and_packages_inputs_as_the_release_workflow_does
    inputs = [WORKFLOW, RELEASE].map do |workflow|
      workflow.fetch(true).fetch("workflow_call").fetch("inputs").slice("changelog", "packages")
              .transform_values { it.except("description") }
    end

    assert_equal inputs.first, inputs.last
  end

  def test_hands_the_token_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s' \"$CUTTER_GITHUB_TOKEN\" | env -u CUTTER_GITHUB_TOKEN ruby cutter/exe/version",
                 STEPS.fetch("Version").fetch("run")
  end

  def test_keeps_the_record_the_version_step_writes_as_an_artifact_named_cutter_version
    record = STEPS.fetch("Version").fetch("env").fetch("CUTTER_VERSION_RECORD")

    assert_equal({ "name" => "cutter-version", "path" => record },
                 STEPS.fetch("Keep the version for the release job").fetch("with").slice("name", "path"))
  end

  def test_gives_the_version_steps_outputs
    assert_equal handed("steps.version"), JOB.fetch("outputs")
  end

  def test_gives_the_jobs_outputs_to_its_caller
    outputs = WORKFLOW.dig(true, "workflow_call", "outputs").transform_values { it["value"] }

    assert_equal handed("jobs.version"), outputs
  end

  def test_asks_for_the_permission_to_read_contents_and_no_other
    assert_equal [{}, { "contents" => "read" }], [WORKFLOW.fetch("permissions"), JOB.fetch("permissions")]
  end

  def test_replaces_the_record_when_the_job_runs_again
    assert STEPS.fetch("Keep the version for the release job").fetch("with").fetch("overwrite")
  end

  private

  def handed(source) = %w[commit version tag versions].to_h { [it, "${{ #{source}.outputs.#{it} }}"] }
end
