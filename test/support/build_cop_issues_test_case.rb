# frozen_string_literal: true

require "support/build_cop_command_test_case"

class BuildCopIssuesTestCase < BuildCopCommandTestCase
  ISSUES = { "CUTTER_REVERT" => "true", "CUTTER_ISSUES" => "true" }.freeze

  def self.open_issue(number, key) = FakeTracker.issue(number, "#{Cutter::Issues::Marker.new(key).line}\n\nText")

  private

  def filed = tracker.changes.grep(FakeTracker::Filed)

  def closed = tracker.changes.grep(FakeTracker::Closed).map(&:number)

  def body = filed.first.body

  def open_issue(...) = self.class.open_issue(...)
end
