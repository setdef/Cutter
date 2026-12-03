# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/desk_test_case"

class IssuesDeskFailureTest < DeskTestCase
  REFUSED = Cutter::GitHub::Error.new("GitHub answered 403 to POST /repos/acme/invoice/issues", status: 403)
  GRANT = "grant issues: write to the job that calls this workflow, and turn issues on in the repository's settings"
  UNTOLD = "::error::#{REFUSED}; Cutter can't file an issue for what this run left undone, so the run fails; " \
           "#{GRANT}\n".freeze
  ISSUE = open_for(12, TRUNK)
  # What the tracker refuses in each test, with the open issue for TRUNK.
  REFUSING = ->(request) { FakeTracker.new([ISSUE], failing: { request => REFUSED }) }

  def test_fails_with_an_error_that_says_to_grant_issues_write_when_github_refuses_the_issue
    assert_equal [1, UNTOLD], [settle(FakeTracker.new(failing: { file: REFUSED }), [TRUNK]), out.string]
  end

  def test_fails_when_it_can_read_no_issues_and_has_one_to_file
    assert_equal [1, UNTOLD], [settle(REFUSING.call(:open_issues), [TRUNK]), out.string]
  end

  def test_warns_and_succeeds_when_it_can_read_no_issues_and_has_none_to_file
    status = settle(REFUSING.call(:open_issues), [], ["build-cop trunk"])

    assert_equal [0, "::warning::#{REFUSED}; Cutter can't read its issues to close any; #{GRANT}\n"],
                 [status, out.string]
  end

  def test_warns_and_succeeds_when_github_refuses_the_update_of_an_issue_that_stays_open
    status = settle(REFUSING.call(:edit), [TRUNK])

    assert_equal [0, "::warning::#{REFUSED}; Cutter can't update #{ISSUE}, which stays open\n"], [status, out.string]
  end

  def test_warns_when_github_refuses_to_close_an_issue
    settle(REFUSING.call(:close), [], ["build-cop trunk"])

    assert_equal "::warning::#{REFUSED}; Cutter can't close #{ISSUE}, and a later run tries again\n", out.string
  end
end
