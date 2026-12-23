# frozen_string_literal: true

require "test_helper"
require "support/branch_failure_test_case"

class ReleaseCommandBranchTagTest < BranchFailureTestCase
  def test_files_the_branchs_issue_when_github_refuses_the_tag
    fail_on(:create_tag, 403)

    assert_equal [0, [BRANCH_ISSUE], []], [run_untagged(ISSUES), filed_titles, github.published]
  end

  def test_waits_for_a_later_run_when_github_fails_to_make_the_tag
    fail_on(:create_tag)

    assert_equal [0, []], [run_untagged(ISSUES), filed_titles]
  end

  def test_closes_the_issue_once_a_run_releases_a_commit_of_the_branch
    @tracker = FakeTracker.new([IssueChanges.open(12, "release branch trunk"),
                                IssueChanges.open(13, "release branch release/1.0")])

    assert_equal [0, [12]], [run_untagged(ISSUES), closed_numbers]
  end
end
