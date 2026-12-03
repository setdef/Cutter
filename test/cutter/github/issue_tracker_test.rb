# frozen_string_literal: true

require "test_helper"
require "support/issue_tracker_test_case"

class GitHubIssueTrackerTest < IssueTrackerTestCase
  def test_lists_the_open_issues_with_the_label_that_the_runs_token_filed_with_a_marker
    stand_in.on(LIST, [issue(12), issue(13, MARKED, "user" => { "login" => "octocat" }), issue(14, "No marker"),
                       issue(15, MARKED, "pull_request" => {})])

    assert_equal([[url(12), MARKED]], tracker.open_issues.map { [it.to_s, it.body] })
  end

  def test_refuses_an_issue_whose_number_is_no_number_of_an_issue
    stand_in.on(LIST, [issue("12/../../x")])

    error = assert_raises(Cutter::GitHub::Error) { tracker.open_issues }
    assert_equal "GitHub's answer holds an issue whose number is no positive integer", error.message
  end
end
