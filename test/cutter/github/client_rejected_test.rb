# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"
require "support/not_bisect_branches"

class GitHubClientRejectedTest < ClientTestCase
  SHA = NotBisectBranches::SHA
  DISPATCH = "POST #{REPO}/actions/workflows/ci.yml/dispatches".freeze
  RUNS = "GET #{REPO}/actions/workflows/ci.yml/runs?created=%3E%3D2026-11-28T14%3A07%3A00Z&per_page=100".freeze

  def test_rejects_a_workflow_that_github_refuses_to_start_for_want_of_a_trigger
    assert_equal 422, rejected(DISPATCH, 422) { cop.start_workflow("ci.yml", "trunk") }
  end

  def test_rejects_a_workflow_file_that_the_repository_lacks
    assert_equal 404, rejected(DISPATCH, 404) { watch.start_workflow("ci.yml", "trunk") }
  end

  def test_rejects_a_workflow_whose_runs_github_refuses_to_list
    assert_equal 403, rejected(RUNS, 403) { cop.runs("ci.yml", Time.utc(2026, 11, 28, 14, 7, 0)) }
  end

  def test_rejects_a_bisect_branch_that_github_refuses_to_create
    assert_equal 404, rejected("POST #{REPO}/git/refs", 404) { cop.create_branch("bisect/#{SHA}", SHA) }
  end

  def test_rejects_a_rerun_that_the_token_may_not_make
    rerun = "POST #{REPO}/actions/runs/2/rerun-failed-jobs"

    statuses = [401, 403].map { |status| rejected(rerun, status) { cop.rerun_failed_jobs(2) } }

    assert_equal [401, 403], statuses
  end

  private

  def rejected(line, status, &)
    stand_in.on(line, { message: "Refused" }, status)
    assert_raises(Cutter::GitHub::Rejected, &).status
  end
end
