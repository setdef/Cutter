# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectFirstFailureTest < BisectTestCase
  # A trial failed once. Its parent runs only once it has failed twice.

  def test_runs_only_the_commit_again
    failing(SECOND)
    tried_with(FIRST, [1, "failure"])

    assert_equal [FakeCI::Rerun.new(11)], taken
  end

  def test_runs_only_the_commit_again_when_no_job_that_failed_on_the_branch_failed
    failing(SECOND)
    tried_with(FIRST, [1, "failure"], [Cutter::BuildCop::RedJob.new("test", :canceled)])

    assert_equal [FakeCI::Rerun.new(11)], taken
  end
end
