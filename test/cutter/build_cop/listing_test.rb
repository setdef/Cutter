# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/job_list"
require "cutter/build_cop/listing"
require "cutter/build_cop/red_job"
require "support/held_ci"

class BuildCopListingTest < Minitest::Test
  def test_lacks_a_job_that_the_run_doesnt_list
    assert_equal ["test"], lacking("test", skipped: ["lint"])
  end

  def test_doesnt_lack_a_job_that_passed_failed_or_was_skipped
    red = [Cutter::BuildCop::RedJob.new("test")]
    passed = [Cutter::BuildCop::PassedJob.new("lint", nil)]

    assert_empty lacking("test", "lint", "deploy", red:, passed:, skipped: ["deploy"])
  end

  def test_doesnt_lack_a_job_of_a_matrix_that_github_skipped
    assert_empty lacking("test (4.1, linux)", skipped: ["test"])
  end

  def test_doesnt_lack_a_job_of_a_called_workflow_whose_call_github_skipped
    assert_empty lacking("release / publish", skipped: ["release"])
  end

  def test_doesnt_lack_a_job_that_a_skipped_name_with_an_expression_may_be
    assert_empty lacking("Test on linux", skipped: ["Test on ${{ matrix.os }}"])
  end

  def test_lacks_a_job_whose_name_only_starts_like_a_skipped_one
    assert_equal ["test-windows", "Lint on linux"],
                 lacking("test-windows", "Lint on linux", skipped: ["test", "Test on ${{ matrix.os }}"])
  end

  private

  def lacking(*names, **listed)
    wanted = Cutter::BuildCop::JobList.new(names.map { Cutter::BuildCop::RedJob.new(it) })
    jobs = HeldCI::Ended.new(red: [], passed: [], **listed)
    Cutter::BuildCop::Listing.new(jobs).lacking(wanted).names
  end
end
