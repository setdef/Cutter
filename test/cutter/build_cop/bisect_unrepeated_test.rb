# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectUnrepeatedTest < BisectTestCase
  def test_reverts_nothing_when_every_commit_passes_the_last_included
    [SECOND, THIRD, BROKE].each { passing(it) }

    assert_equal [["report", "", "2"], true, []], [outputs, decision.stops?, clones.made]
  end

  def test_says_that_the_failure_comes_only_on_the_branch
    [SECOND, THIRD, BROKE].each { passing(it) }

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. Bisecting the 4 commits it tested since the last passing " \
                 "run found none that fails test, not even the last, #{BROKE.short}, and it failed on trunk again " \
                 "after that, so the failure comes only there, and the build cop reverts nothing. trunk stays red " \
                 "until a person fixes it.", decision.summary
  end

  def test_waits_for_the_trial_of_the_last_commit
    passing(SECOND)
    passing(THIRD)
    tried(BROKE, ci_run(12, BROKE, nil))

    assert_equal "none", decision.action
  end

  def test_reports_the_last_commits_trial_when_the_job_didnt_run_there
    passing(SECOND)
    passing(THIRD)
    without_test(BROKE, [1, "success"])

    assert_includes decision.summary, "Its job test didn't run in CI run"
  end
end
