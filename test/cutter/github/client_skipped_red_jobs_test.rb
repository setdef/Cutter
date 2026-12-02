# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/red_jobs"
require "support/client_test_case"

class GitHubClientSkippedRedJobsTest < ClientTestCase
  JOBS = "GET #{REPO}/actions/runs/12/attempts/1/jobs?per_page=100".freeze
  NO_RUNNER = { id: 1, name: "build (macos)", conclusion: "cancelled", steps: [], runner_name: "" }.freeze
  SKIPPED = { id: 2, name: "package (macos)", conclusion: "skipped", steps: [], runner_name: "" }.freeze

  def test_leaves_out_a_job_skipped_for_a_job_that_never_got_a_runner
    stand_in.on(JOBS, { jobs: [NO_RUNNER, SKIPPED] })
    red = cop.red_jobs(12, 1)

    assert_equal [["build (macos)"], true], [red.map(&:to_s), Cutter::BuildCop::RedJobs.new(red).runnerless?]
  end
end
