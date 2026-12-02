# frozen_string_literal: true

require "test_helper"
require "yaml"
require "cutter/build_cop/watch"

class BuildCopWorkflowTest < Minitest::Test
  JOBS = YAML.safe_load_file(File.expand_path("../../.github/workflows/build-cop.yml", __dir__)).fetch("jobs").freeze
  WATCH = JOBS.fetch("watch")
  WATCHES = "${{ !cancelled() && inputs.revert && inputs.watch }}"

  def test_no_job_asks_for_permissions_because_a_caller_that_grants_less_cannot_start_it
    assert_empty JOBS.select { |_name, job| job.key?("permissions") }.keys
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
