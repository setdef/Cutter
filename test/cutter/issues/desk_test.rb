# frozen_string_literal: true

require "test_helper"
require "support/desk_test_case"

class IssuesDeskTest < DeskTestCase
  def test_files_an_issue_for_a_concern_no_open_issue_is_for_and_succeeds
    tracker = FakeTracker.new

    assert_equal [0, [filed(TRUNK)]], [settle(tracker, [TRUNK]), tracker.changes]
  end

  def test_says_in_the_summary_which_issue_it_filed
    settle(FakeTracker.new, [TRUNK])

    assert_equal "Cutter filed https://github.com/acme/invoice/issues/1 for a person to act on.\n", summary
  end

  def test_updates_the_open_issue_for_the_concern_and_files_none
    tracker = FakeTracker.new([open_for(12, TRUNK)])

    assert_equal [0, [FakeTracker::Edited.new(12, TRUNK.body(RUN))]], [settle(tracker, [TRUNK]), tracker.changes]
  end

  def test_says_in_the_summary_which_issue_it_updated
    settle(FakeTracker.new([open_for(12, TRUNK)]), [TRUNK])

    assert_equal "Cutter updated #{FakeTracker.url(12)} for a person to act on.\n", summary
  end
end
