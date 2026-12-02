# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectActsTest < BisectTestCase
  def test_acts_when_its_step_does
    passing(SECOND)
    failing(THIRD)

    assert_predicate decision, :acts?
  end

  def test_acts_when_it_reports_a_commit_since_it_deletes_the_branches
    [SECOND, FIRST, PARENT].each { failing(it) }

    assert_equal ["report", true], [decision.action, decision.acts?]
  end
end
