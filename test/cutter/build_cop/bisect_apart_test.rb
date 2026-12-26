# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectApartTest < BisectTestCase
  def initialize(name)
    # An advisory came out after SECOND's trial and before THIRD's, so every
    # commit fails from then on, SECOND too.
    super
    passing(SECOND)
    tried_with(THIRD, [2, "failure"], [JobTimes.red(BuildCopClock::CREATED + 3000)])
    hold(passed: { 10 => [Cutter::BuildCop::PassedJob.new("test", BuildCopClock::CREATED + 60, id: 7)] })
  end

  def test_doesnt_blame_a_commit_for_a_failure_that_began_after_its_parents_trial
    refute_equal ["revert", THIRD.sha], [decision.action, decision.commit]
  end

  def test_runs_the_job_that_passed_again_beside_the_commit_and_the_branchs_run
    assert_equal [FakeCIAttempts::JobRerun.new(7), FakeCI::Rerun.new(11), FakeCI::Rerun.new(2)], taken
  end

  def test_says_which_job_it_runs_again
    parent = SECOND.short

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. Bisecting the 4 commits it tested since the last passing " \
                 "run found that #{THIRD.short} is the first that fails test, but its parent, #{parent}, passed test " \
                 "in CI run [10](#{PAGE}/10) only before the failure, so the build cop runs the failed jobs of CI " \
                 "run [11](#{PAGE}/11) and CI run [2](#{PAGE}/2) again. At the same time, to tell whether the " \
                 "failure began outside the repository, it runs test again at the commit before, #{parent}, in CI " \
                 "run [10](#{PAGE}/10).", decision.summary
  end
end
