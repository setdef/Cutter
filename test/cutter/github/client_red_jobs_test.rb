# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientRedJobsTest < ClientTestCase
  JOBS = "GET #{REPO}/actions/runs/12/attempts/1/jobs?per_page=30".freeze

  def self.job(name, conclusion, **fields)
    { id: name.sum, name:, conclusion:, steps: [{ name: "Run tests" }], runner_name: "GitHub Actions 1000050598",
      **fields }
  end

  def test_lists_each_job_that_didnt_pass_on_the_attempt_it_asks_for
    jobs(job("lint", "success"), job("test", "failure"), job("docs", "skipped"), job("note", "neutral"),
         job("slow", "timed_out"))

    assert_equal %w[test slow], red_jobs.map(&:to_s)
  end

  def test_reads_a_canceled_job_with_no_steps_and_no_runner_as_one_that_never_got_a_runner
    jobs(job("build (macos)", "cancelled", steps: [], runner_name: ""))

    assert_predicate red, :runnerless?
  end

  def test_reads_a_canceled_job_that_ran_a_step_as_one_that_ran
    jobs(job("test", "cancelled"))

    refute_predicate red, :runnerless?
  end

  def test_reads_a_canceled_job_that_ran_a_step_without_a_runner_name_as_one_that_ran
    jobs(job("test", "cancelled", runner_name: ""))

    refute_predicate red, :runnerless?
  end

  def test_reads_a_canceled_job_that_got_a_runner_as_one_that_ran
    jobs(job("test", "cancelled", steps: []))

    refute_predicate red, :runnerless?
  end

  def test_reads_a_failed_job_with_no_steps_as_one_that_ran
    jobs(job("test", "failure", steps: [], runner_name: nil))

    refute_predicate red, :runnerless?
  end

  private

  def job(...) = self.class.job(...)

  def jobs(*jobs) = stand_in.on(JOBS, { jobs: })

  def red_jobs = cop.attempt_jobs(12, 1).red

  def red = red_jobs.first
end
