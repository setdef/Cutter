# frozen_string_literal: true

require "test_helper"
require "support/branch_failure_test_case"

class ReleaseCommandBranchUnpublishedTest < BranchFailureTestCase
  def test_files_an_issue_for_a_tag_it_made_and_couldnt_release_and_succeeds
    fail_on(:publish_release)

    assert_equal [0, [RELEASE_ISSUE], ["v0.4.0"]], [run_untagged(ISSUES), filed_titles, github.created.map(&:tag)]
  end

  def test_says_to_run_the_release_job_again
    fail_on(:publish_release)
    run_untagged

    assert_equal ["::warning::#{FAILED}; run the release job again\n", "published=false\nrecord=false\n"],
                 [annotations, outputs.lines.last(2).join]
  end

  def test_says_in_the_issue_that_only_this_runs_job_makes_the_release
    fail_on(:publish_release)
    run_untagged(ISSUES)

    assert_includes tracker.changes.first.body, "from the tag, which no later commit's run does"
  end
end
