# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowUntaggedTest < Minitest::Test
  FOLDER = File.expand_path("../../.github/workflows", __dir__)
  WORKFLOW = YAML.safe_load_file(File.join(FOLDER, "release.yml")).freeze
  JOB = WORKFLOW.fetch("jobs").fetch("release")
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }
  VERSION = YAML.safe_load_file(File.join(FOLDER, "version.yml")).fetch("jobs").fetch("version").fetch("steps")
                .to_h { [it["name"], it] }.freeze

  def test_releases_without_a_tag_unless_the_caller_turns_it_off
    input = WORKFLOW.fetch(true).fetch("workflow_call").fetch("inputs").fetch("release-without-tag")

    assert_equal [false, "boolean", true], input.values_at("required", "type", "default")
  end

  def test_hands_the_input_and_cutters_commit_to_the_release_step
    handed = { "CUTTER_RELEASE_WITHOUT_TAG" => "${{ inputs.release-without-tag }}",
               "CUTTER_WORKFLOW_SHA" => "${{ job.workflow_sha }}" }

    assert_equal handed, STEPS.fetch("Release").fetch("env").slice(*handed.keys)
  end

  def test_downloads_the_artifact_the_version_workflow_keeps
    kept = VERSION.fetch("Keep the version for the release job").fetch("with").fetch("name")

    assert_equal kept, STEPS.fetch("Download the version workflow's record").fetch("with").fetch("name")
  end

  def test_reads_the_record_from_the_folder_it_downloads_to
    folder = STEPS.fetch("Download the version workflow's record").fetch("with").fetch("path")

    assert_equal "#{folder}/version.json", STEPS.fetch("Release").fetch("env").fetch("CUTTER_VERSION_RECORD")
  end

  def test_names_the_record_file_as_the_version_workflow_writes_it
    written = VERSION.fetch("Version").fetch("env").fetch("CUTTER_VERSION_RECORD")
    read = STEPS.fetch("Release").fetch("env").fetch("CUTTER_VERSION_RECORD")

    assert_equal File.basename(written), File.basename(read)
  end

  def test_puts_a_run_that_may_release_its_branch_in_the_one_group_of_releases
    assert_includes JOB.fetch("concurrency").fetch("group"), "inputs.release-without-tag && (github.ref_name == 'trunk'"
  end
end
