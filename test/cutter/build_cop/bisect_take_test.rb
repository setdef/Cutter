# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectTakeTest < BisectTestCase
  def test_pushes_the_branch_and_starts_ci_there
    branch = BRANCHES.fetch(SECOND)
    decision.take(live)

    assert_equal [FakeCI::Created.new(branch, SECOND.sha), FakeCI::Started.new("ci.yml", branch)], github.changes
  end

  def test_starts_ci_again_on_a_branch_with_no_run
    branch = BRANCHES.fetch(SECOND)
    hold(branches: [branch])
    decision.take(live)

    assert_equal [FakeCI::Started.new("ci.yml", branch)], github.changes
  end

  def test_pushes_nothing_without_revert
    assert_equal [nil, []], [decision.take(Cutter::BuildCop::Idle.new), github.changes]
  end
end
