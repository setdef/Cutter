# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientRerunTest < ClientTestCase
  RERUN = "POST #{REPO}/actions/runs/12/rerun-failed-jobs".freeze

  def test_runs_the_failed_jobs_of_the_run_again
    stand_in.on(RERUN, {}, 201)
    cop.rerun_failed_jobs(12)

    assert_equal RERUN, request(0).line
  end

  def test_raises_when_github_refuses
    stand_in.on(RERUN, { message: "Resource not accessible by integration" }, 403)

    error = assert_raises(Cutter::GitHub::Error) { cop.rerun_failed_jobs(12) }
    assert_equal "GitHub answered 403 to #{RERUN}", error.message
  end
end
