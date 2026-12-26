# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialBlockedTest < RetrialTestCase
  # An outage began once `build` had passed at the commit, and lasts. The
  # commit's rerun runs `test` alone, which fails. The try of the commit before
  # runs the whole workflow, so `build`, which `test` needs, fails there twice,
  # and GitHub skips `test`.

  def test_doesnt_revert_when_the_outage_fails_a_job_the_failed_one_needs
    build_fails_at(BuildCopClock::LATELY)

    assert_equal [["report", BROKE.sha, "2"], []], [outputs, taken]
  end

  def test_says_how_far_the_commit_before_got
    build_fails_at(BuildCopClock::LATELY)

    assert_includes decision.summary, "but the commit before it, #{PASSED.short}, doesn't get as far as test in CI " \
                                      "run [9](#{PAGE}/9), where build didn't pass, so the failure isn't " \
                                      "#{BROKE.short}'s, and the build cop reverts nothing. It runs the failed jobs at"
  end

  def test_looks_again_at_the_job_that_failed_there
    build_fails_at(BuildCopClock::CREATED + 60)

    assert_equal [FakeCI::Rerun.new(TRY)], taken
  end

  def test_reverts_once_a_run_that_passes_shows_that_the_job_doesnt_run_there
    before([3, "success"], passed: ["build"])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  private

  def build_fails_at(time)
    before([2, "failure"], red: [Cutter::BuildCop::RedJob.new("build", :failed, time)], passed: [])
  end
end
