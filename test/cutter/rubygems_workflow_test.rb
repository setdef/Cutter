# frozen_string_literal: true

require "test_helper"
require "yaml"
require "cutter/waiting_gems"

class RubyGemsWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/rubygems.yml", __dir__)).freeze
  CALL = WORKFLOW.fetch(true).fetch("workflow_call")
  JOB = WORKFLOW.fetch("jobs").fetch("rubygems")
  PUSH = JOB.fetch("steps").find { it["name"] == "Publish to RubyGems.org" }

  def test_ends_with_the_step_that_the_build_cop_knows_a_waiting_job_by
    last = JOB.fetch("steps").last

    assert_equal [Cutter::WaitingGems::SIGN, "steps.#{PUSH.fetch('id')}.outputs.waiting == 'true'"],
                 last.values_at("name", "if")
  end

  def test_sets_no_time_limit_on_the_job_or_on_a_step
    limited = [JOB, *JOB.fetch("steps")].select { it.key?("timeout-minutes") }

    assert_empty(limited.map { it.fetch("name") })
  end

  def test_takes_the_release_workflows_releases_which_a_caller_must_give
    assert_equal [true, "string"], CALL.fetch("inputs").fetch("releases").values_at("required", "type")
  end

  def test_pushes_to_rubygems_and_files_issues
    assert_equal ["${{ inputs.releases }}", "https://rubygems.org", "true"],
                 PUSH.fetch("env").values_at("CUTTER_RELEASES", "CUTTER_RUBYGEMS_URL", "CUTTER_ISSUES")
  end

  def test_downloads_the_gems_for_a_preview_alone_and_fails_for_none
    download = JOB.fetch("steps").find { it["name"] == "Download the gems for the preview" }

    assert_equal ["steps.ruby.outcome == 'success' && inputs.artifact != '' && inputs.releases == '{}'", true],
                 download.values_at("if", "continue-on-error")
  end

  def test_hands_both_tokens_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$ACTIONS_ID_TOKEN_REQUEST_TOKEN\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u ACTIONS_ID_TOKEN_REQUEST_TOKEN ruby cutter/exe/rubygems",
                 PUSH.fetch("run")
  end
end
