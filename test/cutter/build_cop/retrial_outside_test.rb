# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialOutsideTest < RetrialTestCase
  def test_reverts_nothing_when_the_commit_before_fails_too
    fails_lately

    assert_equal [["report", BROKE.sha, "2"], true, [], []], [outputs, decision.stops?, clones.made, taken]
  end

  def test_says_the_failure_isnt_the_commits_and_links_both_runs
    fails_lately

    assert_equal "#{SAID} It runs the failed jobs at #{PASSED.short} again, less and less often, until the run is 24 " \
                 "hours old, or has had the 50 reruns GitHub allows.", decision.summary
  end

  def test_names_only_the_jobs_that_failed_at_both
    before([2, "failure"], red: [JobTimes.red(BuildCopClock::LATELY)], passed: [])
    hold_jobs(2 => [TEST, Cutter::BuildCop::RedJob.new("lint")])

    assert_includes decision.summary, "fails test too in CI run [9]"
  end

  def test_leaves_the_branch_to_a_person_once_the_run_has_had_every_rerun
    before([Cutter::BuildCop::RunnerWait::RERUNS + 1, "failure"], red: [TEST])

    assert_equal [true, "#{SAID} It runs the failed jobs at #{PASSED.short} again only until the run is 24 hours " \
                        "old, or has had the 50 reruns GitHub allows. trunk stays red until a person fixes it."],
                 [decision.stops?, decision.summary]
  end

  def test_deletes_the_branch_once_it_leaves_the_failure_to_a_person
    before([Cutter::BuildCop::RunnerWait::RERUNS + 1, "failure"], red: [TEST])
    hold(branches: [BRANCH])

    assert_equal [FakeCI::Deleted.new(BRANCH)], taken
  end

  SAID = "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit it tested " \
         "since the last passing run, but the commit before it, #{PASSED.short}, fails test too in CI run " \
         "[9](#{PAGE}/9), so the failure isn't #{BROKE.short}'s, and the build cop reverts nothing.".freeze
  private_constant :SAID

  private

  def fails_lately = before([2, "failure"], red: [JobTimes.red(BuildCopClock::LATELY)])
end
