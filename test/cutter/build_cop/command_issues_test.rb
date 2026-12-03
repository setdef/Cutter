# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"
require "support/build_cop_issues_test_case"

class BuildCopCommandIssuesTest < BuildCopIssuesTestCase
  def initialize(name)
    super
    hold_stranded(Cutter::BuildCop::RedJob.new("test", runner: false))
  end

  def test_files_an_issue_for_a_report_that_leaves_the_branch_red_and_succeeds
    assert_equal [0, ["The build cop can't put `trunk` right"]], [command(ISSUES), filed.map(&:title)]
  end

  def test_writes_the_report_in_the_issue_as_plain_text
    command(ISSUES)

    assert_includes body, "```text\ntrunk: CI run 2 (#{PAGE}/2) failed. "
  end

  def test_still_writes_the_report_as_an_error
    command(ISSUES)

    assert_match(/^::error::\*\*trunk\*\*/, out.string)
  end

  def test_files_nothing_and_reads_no_issues_with_revert_false
    command(ISSUES.merge("CUTTER_REVERT" => "false"))

    assert_equal [[], 0], [tracker.changes, tracker.lists]
  end

  def test_fails_as_before_with_issues_off
    assert_equal [1, []], [command(ISSUES.merge("CUTTER_ISSUES" => "false")), tracker.changes]
  end

  def test_fails_when_it_cant_file_the_issue
    @tracker = FakeTracker.new(failing: { file: Cutter::GitHub::Error.new("GitHub answered 403 to POST x") })

    assert_equal 1, command(ISSUES)
  end
end
