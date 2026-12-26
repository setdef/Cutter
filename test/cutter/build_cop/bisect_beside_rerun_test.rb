# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectBesideRerunTest < BisectTestCase
  # A trial failed once, and its commit is to blame if it fails again.

  def test_tries_the_parent_of_the_first_commit_while_it_runs_that_commit_again
    first_failed_once

    assert_equal [*starts.of(PARENT), FakeCI::Rerun.new(11)], taken
  end

  def test_runs_the_job_again_that_passed_at_the_commit_before
    third_failed_once

    assert_equal [FakeCIAttempts::JobRerun.new(6), FakeCI::Rerun.new(11)], taken
  end

  def test_says_what_it_runs_again_and_why
    third_failed_once

    run = "CI run [11](#{PAGE}/11) (on `#{BRANCHES.fetch(THIRD)}`, which tests #{THIRD.short})"

    assert_equal "**trunk**: #{run} failed. A failed job could be flaky, so the build cop runs the failed jobs of " \
                 "#{run} again. At the same time, to tell whether the failure began outside the repository, it runs " \
                 "test again at the commit before, #{SECOND.short}, in CI run [10](#{PAGE}/10).", decision.summary
  end

  private

  def first_failed_once
    failing(SECOND)
    tried_with(FIRST, [1, "failure"])
  end

  def third_failed_once
    passing(SECOND)
    tried_with(THIRD, [1, "failure"])
    hold(passed: { 10 => [JobTimes.passed("test", JobTimes::STARTED, 6)] })
  end
end
