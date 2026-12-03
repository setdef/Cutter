# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"
require "support/not_bisect_branches"

class GitHubClientUnrejectedTest < ClientTestCase
  BRANCH = "bisect/#{NotBisectBranches::SHA}".freeze

  def test_leaves_a_start_that_failed_on_github_as_the_error_a_later_run_decides_again
    dispatch = "POST #{REPO}/actions/workflows/ci.yml/dispatches"

    assert_equal [Cutter::GitHub::Error, 500], failed(dispatch, 500) { cop.start_workflow("ci.yml", "trunk") }
  end

  def test_leaves_a_rerun_of_a_run_that_changed_as_the_error
    # A later run judges a run again that was deleted or changed since the
    # build cop read it.
    rerun = "POST #{REPO}/actions/runs/2/rerun-failed-jobs"

    errors = [404, 409].map { |status| failed(rerun, status) { cop.rerun_failed_jobs(2) } }

    assert_equal [[Cutter::GitHub::Error, 404], [Cutter::GitHub::Error, 409]], errors
  end

  def test_leaves_a_refused_delete_of_a_branch_as_the_error
    # A branch that is already gone is no setup of the caller's.
    delete = "DELETE #{REPO}/git/refs/heads/#{BRANCH}"

    assert_equal [Cutter::GitHub::Error, 422], failed(delete, 422) { cop.delete_branch(BRANCH) }
  end

  private

  def failed(line, status, &)
    stand_in.on(line, { message: "Refused" }, status)
    error = assert_raises(Cutter::GitHub::Error, &)
    [error.class, error.status]
  end
end
