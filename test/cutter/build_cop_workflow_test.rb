# frozen_string_literal: true

require "test_helper"
require "yaml"
require "cutter/build_cop/watch"

class BuildCopWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/build-cop.yml", __dir__)).freeze
  JOBS = WORKFLOW.fetch("jobs")
  WATCH = JOBS.fetch("watch")
  # The step that runs the build cop.
  STEP = JOBS.fetch("build-cop").fetch("steps").find { it["id"] == "build-cop" }
  WATCHES = "${{ !cancelled() && inputs.revert && inputs.watch }}"

  def test_no_job_asks_for_permissions_because_a_caller_that_grants_less_cannot_start_it
    assert_empty JOBS.select { |_name, job| job.key?("permissions") }.keys
  end

  def test_takes_an_apps_private_key_as_a_secret_a_caller_may_leave_out
    secret = WORKFLOW.fetch(true).fetch("workflow_call").fetch("secrets").fetch("app-private-key")

    assert_equal %w[description required], secret.keys.sort
    refute secret.fetch("required")
  end

  def test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_APP_PRIVATE_KEY\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u CUTTER_APP_PRIVATE_KEY ruby cutter/exe/build-cop",
                 STEP.fetch("run")
  end

  def test_the_watch_job_follows_the_build_cop_job_for_a_reverting_watching_caller
    assert_equal ["build-cop", WATCHES], WATCH.values_at("needs", "if")
  end

  def test_a_newer_watch_replaces_the_one_waiting_outside_the_build_cops_group
    assert_equal({ "group" => "cutter-build-cop-watch", "cancel-in-progress" => true }, WATCH.fetch("concurrency"))
  end

  def test_the_watch_job_outlasts_a_watch_and_its_setup
    assert_operator WATCH.fetch("timeout-minutes") * 60, :>, Cutter::BuildCop::Watch::LIMIT
  end
end
