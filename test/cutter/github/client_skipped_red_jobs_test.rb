# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/red_jobs"
require "cutter/build_cop/runnerless"
require "support/client_test_case"

class GitHubClientSkippedRedJobsTest < ClientTestCase
  JOBS = "GET #{REPO}/actions/runs/12/attempts/1/jobs?per_page=30".freeze
  NO_RUNNER = { id: 1, name: "build (macos)", conclusion: "cancelled", steps: [], runner_name: "" }.freeze
  SKIPPED = { id: 2, name: "package (macos)", conclusion: "skipped", steps: [], runner_name: "" }.freeze

  def test_leaves_out_a_job_skipped_for_a_job_that_never_got_a_runner
    stand_in.on(JOBS, { jobs: [NO_RUNNER, SKIPPED] })
    red = cop.attempt_jobs(12, 1).red

    assert_equal ["build (macos)"], red.map(&:to_s)
    assert Cutter::BuildCop::Runnerless.all?(Cutter::BuildCop::RedJobs.new(red))
  end

  def test_lists_only_a_job_that_succeeded_as_passed_and_asks_once
    lint = { id: 3, name: "lint", conclusion: "success", steps: [], runner_name: "" }
    stand_in.on(JOBS, { jobs: [NO_RUNNER, SKIPPED, lint] })
    jobs = cop.attempt_jobs(12, 1)

    assert_equal [["build (macos)"], ["lint"], 1],
                 [jobs.red.map(&:to_s), jobs.passed.map(&:to_s), stand_in.requests.size]
  end
end
