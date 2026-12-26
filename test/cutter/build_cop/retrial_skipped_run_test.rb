# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialSkippedRunTest < RetrialTestCase
  # Every job of the project's CI runs on trunk alone, so GitHub skips them all
  # on a `bisect/` branch, and the run there ends `skipped`.

  def test_reverts_the_commit_when_no_job_runs_on_a_bisect_branch
    before([1, "skipped"], passed: [])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_says_in_the_reverts_message_that_the_commit_before_wasnt_tried_again
    before([1, "skipped"], passed: [])
    decision

    assert_includes clones.events.first.last, "wasn't tried again"
  end

  def test_doesnt_leave_the_commit_on_the_branch_in_the_end
    @tried = { BRANCH => Array.new(3) { ci_run(20 + it, PASSED, "skipped") } }

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end
end
