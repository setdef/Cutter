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

  def test_leaves_the_watchs_issue_open_when_it_has_nothing_to_watch_since_it_started_nothing
    @tracker = FakeTracker.new([OPEN])

    assert_equal [0, []], [watch(FakeWatch.new, ISSUES), tracker.changes]
  end

  def test_still_says_in_the_summary_that_it_watches_nothing
    watch(FakeWatch.new, ISSUES)

    assert_equal "#{Cutter::BuildCop::Watcher::NONE}\n", summary
  end

  def test_closes_the_watchs_issue_once_a_watch_that_waited_the_whole_limit_starts_the_build_cop
    @tracker = FakeTracker.new([OPEN])
    watch(FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }), ISSUES)

    assert_equal [12], tracker.changes.grep(FakeTracker::Closed).map(&:number)
  end
end
