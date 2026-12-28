# frozen_string_literal: true

require "test_helper"
require "support/branch_failure_test_case"

class ReleaseCommandBranchUnreadTest < BranchFailureTestCase
  module UnreadTrunk
    def file(path, commit)
      # The run reads trunk's changelog only to tell whether the release before
      # is recorded.
      %w[trunk].include?(commit) ? raise(Cutter::GitHub::Error.answered("GET /y", 500)) : super
    end
  end

  def setup
    fail_on(:publish_release)
    github.extend(UnreadTrunk)
  end

  def test_files_the_issue_when_github_then_fails_to_say_what_an_earlier_run_left
    assert_equal [0, [RELEASE_ISSUE]], [run_untagged(ISSUES), filed_titles]
  end

  def test_says_that_a_later_run_finishes_what_an_earlier_one_left_when_github_fails_to_say_what
    run_untagged

    assert_includes annotations, "::GitHub answered 500 to GET /y; a later run finishes an earlier release that is "
  end
end
