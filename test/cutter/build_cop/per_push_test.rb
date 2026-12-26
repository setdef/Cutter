# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"

class BuildCopPerPushTest < PerPushTestCase
  def test_reverts_the_one_commit_once_its_parents_run_passed
    assert_equal ["revert", BROKE.sha, "12"], outputs
  end

  def test_says_it_reverts_the_commit_the_run_tested
    assert_equal "**trunk**: per-push run [12](#{PAGE}/12) failed. It failed again, and #{BROKE.short} is the only " \
                 "commit it tested since the last passing run, while the commit before it, #{PASSED.short}, passes " \
                 "test in per-push run [19](#{PAGE}/19), so the build cop reverts it, pushes the revert to trunk, " \
                 "and starts CI there.", decision.summary
  end

  def test_runs_the_failed_jobs_of_a_run_on_its_first_attempt_again
    pushes(ci_run(12, BROKE, "failure"), ci_run(11, PASSED, "success"))

    assert_equal ["rerun", "", "12"], outputs
  end

  def test_judges_the_run_of_the_parent_first_when_it_failed
    pushes(again(12, BROKE, "failure"), again(11, PASSED, "failure"),
           ci_run(10, BEFORE, "success"))
    hold_jobs(11 => [TEST])
    tries(BEFORE)

    assert_equal ["revert", PASSED.sha, "11"], outputs
  end

  def test_passes_over_an_earlier_run_of_the_same_commit_to_the_parents
    pushes(again(13, BROKE, "failure"), ci_run(12, BROKE, "failure"), ci_run(11, PASSED, "success"))
    hold(jobs: { 13 => [TEST] })

    assert_equal ["revert", BROKE.sha, "13"], outputs
  end
end
