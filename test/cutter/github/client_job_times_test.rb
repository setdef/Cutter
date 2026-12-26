# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientJobTimesTest < ClientTestCase
  STARTED = Time.utc(2026, 12, 2, 3, 52, 5)
  ENDED = STARTED + 10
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
    assert_equal([["test", ENDED], ["build", nil]], ended)
  end

  def test_reads_when_each_red_job_started
    assert_equal [STARTED, STARTED], cop.attempt_jobs(12, 1).red.map(&:started)
  end

  def test_reads_the_id_of_each_job_that_passed_and_when_it_started
    passed = cop.attempt_jobs(12, 1).passed.map { [it.to_s, it.id, it.started] }

    assert_equal [["lint", 1, STARTED]], passed
  end

  def test_reads_the_names_of_the_jobs_github_skipped
    skipped = { **JOB, name: "deploy", conclusion: "skipped" }
    stand_in.on("GET #{REPO}/actions/runs/12/attempts/2/jobs?per_page=30", { jobs: [*JOBS, skipped] })

    assert_equal ["deploy"], cop.attempt_jobs(12, 2).skipped
  end

  private

  def ended = cop.attempt_jobs(12, 1).red.map { [it.to_s, it.ended] }
end
