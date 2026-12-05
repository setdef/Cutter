# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopNeverStartedRevertTest < BisectTestCase
  WORKFLOW = ".github/workflows/ci.yml"

  def test_reverts_the_commit_of_a_run_that_never_started_and_runs_nothing_again
    hold_never_started(trunk: [PASSED, BROKE])

    assert_equal [["revert", BROKE.sha, "2"], false], [outputs, decision.stops?]
  end

  def test_says_the_run_never_started
    hold_never_started(trunk: [PASSED, BROKE])

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) never started. It has no jobs to run again, and " \
                 "#{BROKE.short} is the only commit it tested since the last passing run, so the build cop " \
                 "reverts it, pushes the revert to trunk, and starts CI there.", decision.summary
  end

  def test_says_it_in_the_revert_that_changes_a_workflow_file
    hold_never_started(trunk: [PASSED, BROKE], files: { BROKE.sha => [WORKFLOW] }, app: true)

    assert_includes decision.summary, "CI run [2](#{PAGE}/2) never started. It has no jobs to run again, and "
  end
end
