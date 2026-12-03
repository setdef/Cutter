# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherSetupStopTest < WatcherTestCase
  ISSUES = { "CUTTER_ISSUES" => "true", "CUTTER_DAYS" => "many" }.freeze
  PROBLEM = "the days input is many, and it has to be a number above 0 and at most 400"

  def test_files_the_watchs_issue_for_a_days_input_it_cant_read_and_succeeds
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] })

    assert_equal [0, ["The build cop's watch stops every run"], []],
                 [watch(github, ISSUES), filed.map(&:title), github.starts]
  end

  def test_writes_the_problem_in_the_issue_and_still_as_an_error
    watch(FakeWatch.new, ISSUES)

    assert_equal ["```text\n#{PROBLEM}\n```", "::error::#{PROBLEM}\n"],
                 [filed.first.body[/```text\n.*?\n```/m], out.string]
  end

  def test_fails_as_before_with_issues_off
    assert_equal [1, []], [watch(FakeWatch.new, ISSUES.merge("CUTTER_ISSUES" => "false")), tracker.changes]
  end

  private

  def filed = tracker.changes.grep(FakeTracker::Filed)
end
