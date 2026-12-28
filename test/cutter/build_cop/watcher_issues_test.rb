# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "cutter/issues/marker"
require "support/watcher_test_case"

class BuildCopWatcherIssuesTest < WatcherTestCase
  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  ENDED = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 })
  OPEN = FakeTracker.issue(12, "#{Cutter::Issues::Marker.new('build-cop watch').line}\n\nText")

  def test_files_an_issue_when_github_rejects_the_start_of_the_build_cop_and_succeeds
    github = ENDED.dup
    github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Rejected.new("GitHub answered 422", status: 422) }

    assert_equal [0, ["The build cop's watch stops every run"]],
                 [watch(github, ISSUES), tracker.changes.grep(FakeTracker::Filed).map(&:title)]
  end

  def test_closes_the_watchs_issue_once_github_starts_the_build_cop
    @tracker = FakeTracker.new([OPEN])
    watch(FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 }), ISSUES)

    assert_equal [12], tracker.changes.grep(FakeTracker::Closed).map(&:number)
  end
end
