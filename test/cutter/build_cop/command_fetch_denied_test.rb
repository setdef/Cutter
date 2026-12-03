# frozen_string_literal: true

require "test_helper"
require "cutter/git"
require "support/build_cop_issues_test_case"

class BuildCopCommandFetchDeniedTest < BuildCopIssuesTestCase
  MESSAGE = "GitHub answered 404 to the fetch of trunk"
  SAME = "#{MESSAGE}; a later run gets the same answer until you put your setup right".freeze

  def test_files_the_setup_issue_for_a_fetch_github_denied_and_succeeds
    assert_equal [0, ["The build cop's setup stops every run"]], [command(ISSUES), filed.map(&:title)]
  end

  def test_writes_the_denial_in_the_issue
    command(ISSUES)

    assert_includes body, "```text\n#{SAME}\n```"
  end

  def test_still_writes_the_denial_as_an_error
    command(ISSUES)

    assert_equal "::error::#{SAME}\n", out.string
  end

  def test_writes_none_as_the_action
    command(ISSUES)

    assert_equal "action=none\ncommit=\nrun=\n", outputs
  end

  def test_fails_as_before_with_revert_false
    assert_equal [1, []], [command(ISSUES.merge("CUTTER_REVERT" => "false")), tracker.changes]
  end

  def test_updates_the_open_setup_issue_rather_than_filing_another
    @tracker = FakeTracker.new([open_issue(13, "build-cop setup")])
    command(ISSUES)

    assert_equal [[13], []], [tracker.changes.grep(FakeTracker::Edited).map(&:number), filed]
  end

  private

  def github = @github ||= FakeCI.new(error: Cutter::FetchDenied.new(MESSAGE))
end
