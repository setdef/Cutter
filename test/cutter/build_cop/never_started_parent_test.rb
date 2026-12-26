# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopNeverStartedParentTest < BisectTestCase
  def initialize(name)
    super
    hold_never_started
    [SECOND, FIRST].each { tried_with(it, [1, "failure"], []) }
  end

  def test_runs_nothing_again_beside_the_try_of_the_parent
    assert_equal [FakeCI::Created, FakeCI::Started], taken.map(&:class)
  end

  def test_reverts_the_first_commit_when_ci_starts_at_its_parent
    passing(PARENT)

    assert_equal ["revert", FIRST.sha], [decision.action, decision.commit]
  end

  def test_reports_the_first_commit_when_ci_never_starts_at_its_parent
    tried_with(PARENT, [1, "failure"], [])

    assert_equal [["report", FIRST.sha, "2"], true],
                 [outputs, decision.summary.include?("its parent, #{PARENT.short}, fails them too")]
  end
end
