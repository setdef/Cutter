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
    assert_canceled_reads(:stranded, steps: [], runner_name: "")
  end

  def test_reads_a_canceled_job_that_ran_a_step_as_one_that_was_canceled
    assert_canceled_reads(:canceled)
  end

  def test_reads_a_canceled_job_that_ran_a_step_without_a_runner_name_as_one_that_was_canceled
    assert_canceled_reads(:canceled, runner_name: "")
  end

  def test_reads_a_canceled_job_that_got_a_runner_as_one_that_was_canceled
    assert_canceled_reads(:canceled, steps: [])
  end

  def test_reads_a_job_that_failed_with_no_steps_and_one_that_timed_out_as_failed
    jobs(job("test", "failure", steps: [], runner_name: nil), job("slow", "timed_out"))

    assert_equal %i[failed failed], endings
  end

  private

  def assert_canceled_reads(ending, **fields)
    jobs(job("test", "cancelled", **fields))

    assert_equal [ending], endings
  end

  def job(...) = self.class.job(...)

  def jobs(*jobs) = stand_in.on(JOBS, { jobs: })

  def red_jobs = cop.attempt_jobs(12, 1).red

  def endings = red_jobs.map(&:ending)
end
