# frozen_string_literal: true

require "test_helper"
require "support/branch_failure_test_case"

class ReleaseCommandBranchFailureTest < BranchFailureTestCase
  def test_succeeds_and_warns_that_a_later_run_releases_when_github_fails
    fail_on(:tags)

    assert_equal [0, "::warning::#{FAILED}#{LATER}\n"], [run_untagged(ISSUES), annotations]
  end

  def test_files_nothing_for_a_failure_that_a_later_run_may_not_meet
    fail_on(:tags)
    run_untagged(ISSUES)

    assert_equal [[], "published=false\nrecord=false\n"], [filed_titles, outputs]
  end

  def test_files_an_issue_for_a_refusal_that_every_later_run_meets_and_succeeds
    fail_on(:tags, 403)

    assert_equal [0, [BRANCH_ISSUE]], [run_untagged(ISSUES), filed_titles]
  end

  def test_says_that_no_run_gets_past_the_refusal
    fail_on(:tags, 403)
    run_untagged

    assert_equal "::warning::GitHub answered 403 to GET /x; no run for trunk gets past this until you put the cause " \
                 "right\n", annotations
  end

  def test_succeeds_and_warns_when_the_issue_cant_be_filed
    fail_on(:tags, 403)
    @tracker = FakeTracker.new(failing: { file: Cutter::GitHub::Error.answered("POST /issues", 500) })

    assert_equal [0, "::warning::GitHub answered 500 to POST /issues; Cutter can't file an issue for what this run " \
                     "left undone, which only the run's page says\n"], [run_untagged(ISSUES), annotations.lines.last]
  end
end
