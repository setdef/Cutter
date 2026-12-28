# frozen_string_literal: true

require "test_helper"
require "yaml"

class PrepareWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/prepare.yml", __dir__)).freeze
  JOB = WORKFLOW.fetch("jobs").fetch("prepare")
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }.freeze

  def test_takes_no_input
    refute WORKFLOW.fetch(true).fetch("workflow_call").key?("inputs")
  end

  def test_always_gives_the_other_jobs_a_commit
    assert_equal "${{ steps.prepare.outputs.commit || github.sha }}", JOB.fetch("outputs").fetch("commit")
  end

  def test_keeps_the_token_out_of_the_environment_that_the_record_command_gets
    assert_equal "exec env -u CUTTER_GITHUB_TOKEN ruby cutter/exe/prepare < <(printf '%s' \"$CUTTER_GITHUB_TOKEN\")",
                 STEPS.fetch("Prepare").fetch("run")
  end

  def test_fails_no_run_for_a_download_of_cutter_or_its_ruby
    names = ["Check out Cutter at the commit the caller pinned", "Install Ruby"]

    assert_equal([true, true], STEPS.values_at(*names).map { it.fetch("continue-on-error") })
  end

  def test_leaves_the_release_job_the_note_that_prepare_wrote
    download = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
                   .fetch("jobs").fetch("release").fetch("steps")
                   .find { it["name"] == "Download what the prepare job made" }

    assert_equal STEPS.fetch("Keep the commit for the release job").fetch("with").fetch("name"),
                 download.fetch("with").fetch("pattern")
  end
end
