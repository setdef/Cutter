# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/build_cop_issues_test_case"

class BuildCopCommandIssuesRejectedTest < BuildCopIssuesTestCase
  MESSAGE = "GitHub answered 404 to GET /repos/acme/invoice/installation"
  SAME = "#{MESSAGE}; a later run gets the same answer until you put your setup right".freeze

  def test_files_an_issue_for_a_refusal_every_run_gets_and_succeeds
    assert_equal [0, ["GitHub refuses a request that every run of the build cop makes"]],
                 [command(ISSUES), filed.map(&:title)]
  end

  def test_writes_the_refusal_in_the_issue
    command(ISSUES)

    assert_includes body, "```text\n#{SAME}\n```"
  end

  def test_fails_as_before_with_revert_false
    assert_equal [1, []], [command(ISSUES.merge("CUTTER_REVERT" => "false")), tracker.changes]
  end

  private

  def github = @github ||= FakeCI.new(error: Cutter::GitHub::Rejected.new(MESSAGE, status: 404))
end
