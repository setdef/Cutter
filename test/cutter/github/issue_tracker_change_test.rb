# frozen_string_literal: true

require "test_helper"
require "json"
require "support/issue_tracker_test_case"

class GitHubIssueTrackerChangeTest < IssueTrackerTestCase
  PATCHED = "PATCH /repos/acme/invoice/issues/12"

  def test_edits_the_body_of_an_issue
    stand_in.on(PATCHED, issue(12))
    tracker.edit(12, MARKED)

    assert_equal({ "body" => MARKED }, JSON.parse(request(0).body))
  end

  def test_closes_an_issue_as_completed_with_its_new_body
    stand_in.on(PATCHED, issue(12))
    tracker.close(12, MARKED)

    assert_equal({ "body" => MARKED, "state" => "closed", "state_reason" => "completed" }, JSON.parse(request(0).body))
  end
end
