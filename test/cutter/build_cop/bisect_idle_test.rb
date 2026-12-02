# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectIdleTest < BisectTestCase
  def test_deletes_no_branch_without_revert
    hold(branches: BRANCHES.values_at(SECOND, THIRD))
    passing(SECOND)
    failing(THIRD)

    assert_equal [nil, []], [decision.take(Cutter::BuildCop::Idle.new), github.changes]
  end
end
