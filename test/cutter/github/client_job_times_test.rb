# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientJobTimesTest < ClientTestCase
  # A run in progress, one of whose jobs GitHub gives no end yet.
  JOB = { id: 1, steps: [{}], runner_name: "", started_at: "2026-12-02T03:52:05Z",
          completed_at: "2026-12-02T03:52:15Z" }.freeze
  JOBS = [{ **JOB, name: "lint", conclusion: "success" }, { **JOB, name: "test", conclusion: "failure" },
          { **JOB, name: "build", conclusion: nil, completed_at: nil }].freeze

  def initialize(name)
    super
    stand_in.on("GET #{REPO}/actions/runs/12/attempts/1/jobs?per_page=30", { jobs: JOBS })
  end

  def test_reads_when_each_red_job_ended
    assert_equal([["test", Time.utc(2026, 12, 2, 3, 52, 15)], ["build", nil]], ended)
  end

  def test_reads_when_each_job_that_passed_started
    started = cop.attempt_jobs(12, 1).passed.map { [it.to_s, it.started] }

    assert_equal [["lint", Time.utc(2026, 12, 2, 3, 52, 5)]], started
  end

  private

  def ended = cop.attempt_jobs(12, 1).red.map { [it.to_s, it.ended] }
end
