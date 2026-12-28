# frozen_string_literal: true

require "cutter/issues/marker"
require "support/fake_tracker"

module IssueChanges
  def self.open(number, key)
    # An earlier run filed it for the problem `key`.
    FakeTracker.issue(number, "#{Cutter::Issues::Marker.new(key).line}\n\nText")
  end

  private

  def filed_titles = tracker.changes.grep(FakeTracker::Filed).map(&:title)

  def closed_numbers = tracker.changes.grep(FakeTracker::Closed).map(&:number).sort
end
