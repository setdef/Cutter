# frozen_string_literal: true

require "test_helper"
require "support/desk_test_case"

class IssuesDeskCloseTest < DeskTestCase
  def test_closes_the_open_issue_of_a_problem_the_run_found_gone
    tracker = FakeTracker.new([open_for(12, TRUNK)])
    settle(tracker, [], ["build-cop trunk"])

    closing = "#{TRUNK.body('[Run 5](x)')}\n\n#{RUN} found the work done or the cause gone."

    assert_equal [FakeTracker::Closed.new(12, closing)], tracker.changes
  end

  def test_says_in_the_summary_which_issue_it_closed
    settle(FakeTracker.new([open_for(12, TRUNK)]), [], ["build-cop trunk"])

    assert_equal "Cutter closed #{FakeTracker.url(12)}, since this run found the work done or the cause gone.\n",
                 summary
  end

  def test_closes_each_open_issue_of_a_problem_that_two_runs_at_once_filed_for
    tracker = FakeTracker.new([open_for(13, TRUNK), open_for(12, TRUNK)])
    settle(tracker, [], ["build-cop trunk"])

    assert_equal [12, 13], tracker.changes.map(&:number).sort
  end

  def test_leaves_open_the_issue_of_a_problem_the_run_found_gone_and_then_met
    tracker = FakeTracker.new([open_for(12, TRUNK)])
    settle(tracker, [TRUNK], ["build-cop trunk"])

    assert_equal [FakeTracker::Edited.new(12, TRUNK.body(RUN))], tracker.changes
  end

  def test_closes_nothing_for_a_problem_no_open_issue_is_for
    tracker = FakeTracker.new([open_for(12, TRUNK)])

    assert_equal [0, []], [settle(tracker, [], ["build-cop release/1.0"]), tracker.changes]
  end
end
