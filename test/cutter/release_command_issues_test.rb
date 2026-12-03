# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/issue_changes"

class ReleaseCommandIssuesTest < CommandTestCase
  include IssueChanges

  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze

  def test_files_an_issue_for_a_tag_a_check_stops_and_succeeds
    assert_equal [0, ["Cutter can't finish the release of `v0.4`"]],
                 [run_with(ISSUES.merge("GITHUB_REF_NAME" => "v0.4")), filed_titles]
  end

  def test_fails_as_before_with_issues_off
    assert_equal [1, []], [run_with("GITHUB_REF_NAME" => "v0.4"), tracker.changes]
  end

  def test_closes_the_issue_of_a_tag_whose_release_is_finished
    @github = FakeGitHub.new(jobs: PASSED, **InvoiceRepository::RECORDED)
    @tracker = FakeTracker.new([IssueChanges.open(12, "release v0.4.0")])

    assert_equal [0, [12]], [run_with(ISSUES), closed_numbers]
  end

  def test_closes_the_issue_of_a_release_held_for_want_of_an_app_once_it_publishes_one
    @tracker = FakeTracker.new([IssueChanges.open(12, "release app")])

    assert_equal [0, [12]], [run_with(ISSUES), closed_numbers]
  end
end
