# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientCommitTest < ClientTestCase
  def test_gives_the_jobs_of_another_run
    stand_in.on("GET #{REPO}/actions/runs/5/jobs?filter=latest&per_page=30",
                { total_count: 1, jobs: [{ id: 1, name: "test", conclusion: "success", steps: [] }] })

    assert_equal([["test", true]], client.run_jobs(5).map { [it.name, it.passed?] })
  end
end
