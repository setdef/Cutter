# frozen_string_literal: true

require "test_helper"
require "json"
require "support/issue_tracker_test_case"

class GitHubIssueTrackerFileTest < IssueTrackerTestCase
  FILED = "POST /repos/acme/invoice/issues"

  def test_files_an_issue_with_the_label_and_returns_its_page
    stand_in.on(FILED, issue(16), 201)

    assert_equal [url(16), { "title" => "Cutter's build cop leaves trunk red", "body" => MARKED,
                             "labels" => ["cutter"] }],
                 [tracker.file("Cutter's build cop leaves trunk red", MARKED), JSON.parse(request(0).body)]
  end

  def test_raises_when_github_refuses_the_issue
    stand_in.on(FILED, {}, 403)

    error = assert_raises(Cutter::GitHub::Error) { tracker.file("Title", MARKED) }
    assert_equal "GitHub answered 403 to POST /repos/acme/invoice/issues", error.message
  end
end
