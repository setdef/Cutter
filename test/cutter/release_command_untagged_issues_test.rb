# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/untagged_test_case"

class ReleaseCommandUntaggedIssuesTest < UntaggedTestCase
  include IssueChanges

  APP_ISSUE = "Cutter can't release a commit whose workflow files differ from the default branch's"

  def test_files_an_issue_saying_to_give_an_app_when_the_workflow_files_differ_and_there_is_none
    assert_equal [0, [APP_ISSUE]], files_for_default_branch("stable")
  end

  def test_says_in_the_issue_that_cutter_tried_to_tag_its_commit
    files_for_default_branch("stable")
    body = tracker.changes.grep(FakeTracker::Filed).fetch(0).body

    assert_includes body, "A run for a branch tried to tag its commit and release it"
  end

  def test_files_the_issue_when_the_event_gave_no_default_branch_since_no_run_is_then_for_it
    assert_equal [0, [APP_ISSUE]], files_for_default_branch("")
  end

  def test_files_nothing_for_a_release_held_on_the_default_branch_since_the_next_commit_releases_it
    held(differing: true)

    assert_equal [0, []], [run_untagged({ "CUTTER_ISSUES" => "true" }), filed_titles]
  end

  def test_files_nothing_for_a_release_held_for_another_reason
    held(differing: true, app: "the app-id input is set, but the release step got no app-private-key secret")
    run_untagged({ "CUTTER_ISSUES" => "true" })

    assert_empty filed_titles
  end

  def test_closes_the_issue_for_want_of_an_app_once_the_run_releases_its_commit
    @tracker = FakeTracker.new([IssueChanges.open(12, "release app")])

    assert_equal [0, [12]], [run_untagged({ "CUTTER_ISSUES" => "true" }), closed_numbers]
  end

  private

  def files_for_default_branch(name)
    held(differing: true)
    [run_untagged({ "CUTTER_ISSUES" => "true", "CUTTER_DEFAULT_BRANCH" => name }), filed_titles]
  end
end
