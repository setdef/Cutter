# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialLookTest < RetrialTestCase
  CREATED = BuildCopClock::CREATED
  NOW = BuildCopClock::NOW

  def test_looks_again_at_the_commit_before_alone_once_the_failure_has_lasted_as_long_again
    fails_at(CREATED + ((NOW - CREATED) / 2))

    assert_equal [["rerun", "", "9"], [FakeCI::Rerun.new(TRY)]], [outputs, taken]
  end

  def test_looks_at_nothing_before_that
    fails_at(CREATED + ((NOW - CREATED) / 2) + 1)

    assert_equal ["report", []], [decision.action, taken]
  end

  def test_says_what_it_looks_for
    fails_at(CREATED + 60)

    assert_equal "**trunk**: CI run [9](#{PAGE}/9) (on `#{BRANCH}`, which tests #{PASSED.short}) failed. The commit " \
                 "after it fails the same, so the failure isn't that commit's. The build cop runs the failed jobs " \
                 "here again, to see whether the failure has ended: test.", decision.summary
  end

  def test_keeps_the_branchs_issue_open_while_it_looks
    fails_at(CREATED + 60)

    assert_equal [true, false], [decision.pending?, decision.stops?]
  end

  private

  def fails_at(time) = before([2, "failure"], red: [JobTimes.red(time)])
end
