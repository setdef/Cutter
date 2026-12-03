# frozen_string_literal: true

require "test_helper"
require "cutter/issues"
require "support/desk_test_case"

class IssuesTest < DeskTestCase
  SETTINGS = { "CUTTER_ISSUES" => "true", "GITHUB_SERVER_URL" => "https://github.com",
               "GITHUB_REPOSITORY" => "acme/invoice", "GITHUB_RUN_ID" => "7" }.freeze

  def test_files_through_the_tracker_with_a_link_to_the_run
    tracker = FakeTracker.new
    StepEnvironment.open { Cutter::Issues.desk(SETTINGS, tracker, Cutter::Step.new(it, out)).settle([TRUNK], [], 1) }

    assert_equal [filed(TRUNK)], tracker.changes
  end

  def test_files_nothing_and_keeps_the_status_while_issues_are_off
    tracker = FakeTracker.new
    desk = Cutter::Issues.desk(SETTINGS.merge("CUTTER_ISSUES" => "false"), tracker, nil)

    assert_equal [1, []], [desk.settle([TRUNK], ["build-cop trunk"], 1), tracker.changes]
  end
end
