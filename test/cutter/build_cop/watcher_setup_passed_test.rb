# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"
require "support/watcher_test_case"

class BuildCopWatcherSetupPassedTest < WatcherTestCase
  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  OPEN = FakeTracker.issue(12, "#{Cutter::Issues::Marker.new('build-cop watch').line}\n\nText")

  def test_fails_without_a_token_and_files_nothing_since_it_has_none_to_file_with
    assert_equal [1, []], [watch(TokenlessWatch.new, ISSUES), tracker.changes]
  end

  def test_closes_the_watchs_issue_once_a_watch_gets_past_the_stop_with_nothing_to_watch
    @tracker = FakeTracker.new([OPEN])
    watch(FakeWatch.new, ISSUES)

    assert_equal [12], tracker.changes.grep(FakeTracker::Closed).map(&:number)
  end
end
