# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectCleanedTest < BisectTestCase
  def test_deletes_the_branches_once_the_revert_lands
    deleted = branched(SECOND, THIRD)
    passing(SECOND)
    failing(THIRD)
    decision.take(live)

    assert_equal [FakeCI::Started.new("ci.yml", "trunk"), *deleted], github.changes
  end

  def test_acts_when_its_step_does
    branched(SECOND, THIRD)
    passing(SECOND)
    failing(THIRD)

    assert_predicate decision, :acts?
  end

  def test_says_why_the_revert_didnt_land_and_deletes_the_branches
    deleted = branched(SECOND, THIRD)
    passing(SECOND)
    failing(THIRD)
    @clones = FakeClones.new(problem: "trunk moved")

    assert_equal ["trunk moved", deleted], [decision.take(live), github.changes]
  end

  def test_deletes_the_branches_after_a_report
    deleted = branched(FIRST, PARENT)
    [SECOND, FIRST, PARENT].each { failing(it) }
    decision.take(live)

    assert_equal deleted, github.changes
  end

  private

  def branched(*tried)
    # The branches of `tried` are still there, beside a branch of another
    # bisection. Returns their deletions.
    branches = BRANCHES.values_at(*tried)
    hold(branches: [*branches, "bisect/#{'f' * 40}"])
    branches.map { FakeCI::Deleted.new(it) }
  end
end
