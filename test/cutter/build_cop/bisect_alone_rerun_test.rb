# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectAloneRerunTest < BisectTestCase
  # A trial failed once, and the build cop runs nothing beside its rerun.

  def test_runs_only_the_commit_again_while_its_parents_try_runs
    failing(SECOND)
    tried_with(FIRST, [1, "failure"])
    tried(PARENT, ci_run(12, PARENT, nil))

    assert_equal [FakeCI::Rerun.new(11)], taken
  end

  def test_runs_only_the_commit_again_while_others_are_left_before_it
    tried_with(SECOND, [1, "failure"])

    assert_equal [FakeCI::Rerun.new(10)], taken
  end

  def test_runs_only_the_commit_again_when_no_job_that_failed_on_the_branch_failed
    failing(SECOND)
    tried_with(FIRST, [1, "failure"], [Cutter::BuildCop::RedJob.new("test", :canceled)])

    assert_equal [FakeCI::Rerun.new(11)], taken
  end
end
