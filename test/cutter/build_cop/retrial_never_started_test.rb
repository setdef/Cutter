# frozen_string_literal: true

require "test_helper"
require "support/never_started_test_case"

class BuildCopRetrialNeverStartedTest < NeverStartedTestCase
  def test_starts_ci_there_again
    never_started(NOW - 60)

    assert_equal [["rerun", "", "9"], STARTED], [outputs, taken]
  end

  def test_waits_as_long_as_it_has_lasted_before_it_starts_ci_there_again
    never_started(NOW - (2 * HOUR), NOW - HOUR + 1)

    assert_equal [["report", BROKE.sha, "2"], []], [outputs, taken]
  end

  def test_leaves_the_branch_to_a_person_a_day_after_the_first_try
    never_started(NOW - AGE, NOW - HOUR)

    assert_equal ["report", true], [decision.action, decision.stops?]
    assert_match(/again only until the run is 24 hours old.* until a person fixes it\.\z/, decision.summary)
  end
end
