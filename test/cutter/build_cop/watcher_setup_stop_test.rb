# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"
require "support/watcher_test_case"

class BuildCopWatcherSetupStopTest < WatcherTestCase
  ISSUES = { "CUTTER_ISSUES" => "true", "CUTTER_DAYS" => "many" }.freeze
  PROBLEM = "the days input is many, and it has to be a number above 0 and at most 400"
  OPEN = FakeTracker.issue(12, "#{Cutter::Issues::Marker.new('build-cop watch').line}\n\nText")

  def test_files_nothing_for_a_days_input_it_cant_read_and_succeeds_since_the_build_cop_job_files_its_issue
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] })

    assert_equal [0, [], []], [watch(github, ISSUES), tracker.changes, github.starts]
  end

  def test_closes_not_the_watchs_open_issue_since_it_started_nothing
    @tracker = FakeTracker.new([OPEN])
    watch(FakeWatch.new, ISSUES)

    assert_empty tracker.changes
  end

  def test_still_writes_the_problem_as_an_error
    watch(FakeWatch.new, ISSUES)

    assert_equal "::error::#{PROBLEM}\n", out.string
  end

  def test_still_writes_the_problem_in_the_summary
    watch(FakeWatch.new, ISSUES)

    assert_equal "#{PROBLEM}\n", summary
  end

  def test_fails_as_before_with_issues_off
    assert_equal [1, []], [watch(FakeWatch.new, ISSUES.merge("CUTTER_ISSUES" => "false")), tracker.changes]
  end
end
