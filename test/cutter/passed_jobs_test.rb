# frozen_string_literal: true

require "test_helper"
require "support/fake_github"
require "cutter/passed_jobs"
require "cutter/tag"

class PassedJobsTest < Minitest::Test
  OWN_ID = 30

  def initialize(name)
    super
    @jobs = []
  end

  def test_passes_when_every_other_job_succeeded
    job(10, "test", "success")
    job(20, "package", "success")

    assert_nil problem
  end

  def test_leaves_out_the_job_that_checks_while_it_runs
    job(10, "test", "success")
    job(OWN_ID, "release / release", nil)

    assert_nil problem
  end

  def test_counts_a_job_named_like_the_one_that_checks
    job(10, "release / release", "failure")
    job(OWN_ID, "release / release", nil)

    assert_equal "release / release did not pass in this run, so v0.4.0 is not released", problem
  end

  def test_stops_on_a_failed_job
    job(10, "test", "failure")
    job(20, "package", "success")

    assert_equal "test did not pass in this run, so v0.4.0 is not released", problem
  end

  def test_counts_a_skipped_a_cancelled_and_an_unfinished_job_as_not_passed
    job(10, "lint", "skipped")
    job(11, "docs", "cancelled")
    job(12, "test (windows)", nil)

    assert_equal "lint, docs, and test (windows) did not pass in this run, so v0.4.0 is not released", problem
  end

  def test_names_two_jobs_with_and
    job(10, "lint", "failure")
    job(11, "docs", "failure")

    assert_equal "lint and docs did not pass in this run, so v0.4.0 is not released", problem
  end

  private

  def job(id, name, conclusion) = @jobs << Cutter::Job.new(id, name, conclusion)

  def problem = Cutter::PassedJobs.new(FakeGitHub.new(jobs: @jobs), OWN_ID, Cutter::Tag.new("v0.4.0")).problem
end
