# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/trial_branch"
require "cutter/build_cop/trial_branches"
require "support/build_cop_test_case"

class BuildCopTrialBranchesTest < BuildCopTestCase
  # Two steps of one run try the same commit, each with a TrialBranch.
  NAME = "bisect/#{PASSED.sha}".freeze

  def test_creates_a_branch_once_for_two_steps
    two_steps { it.create(github) }

    assert_equal [FakeCI::Created.new(NAME, PASSED.sha)], github.changes
  end

  def test_deletes_a_branch_once_for_two_steps
    hold(branches: [NAME])
    two_steps { it.delete(github) }

    assert_equal [FakeCI::Deleted.new(NAME)], github.changes
  end

  private

  def two_steps(&)
    shared = branches
    Array.new(2) { Cutter::BuildCop::TrialBranch.new(PASSED.sha, shared) }.each(&)
  end
end
