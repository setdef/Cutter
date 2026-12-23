# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectStrandedTest < BisectTestCase
  NO_TEST_RUNNER = Cutter::BuildCop::RedJob.new("test", runner: false)
  NO_LINT_RUNNER = Cutter::BuildCop::RedJob.new("lint", runner: false)

  LAST = Cutter::BuildCop::RunnerWait::RERUNS + 1

  def test_reports_a_trial_whose_job_never_got_a_runner_in_its_last_rerun_either
    tried_with(SECOND, [LAST, "failure"], [NO_TEST_RUNNER])

    assert_equal "**trunk**: CI run [10](#{PAGE}/10) failed. Its job test never got a runner on " \
                 "`#{BRANCHES.fetch(SECOND)}`, which tests #{SECOND.short}, so the build cop can't tell whether " \
                 "that commit fails it, and reverts nothing. It runs such a job again only until the run is 24 " \
                 "hours old, or has had the 50 reruns GitHub allows. trunk stays red until a person fixes it.",
                 decision.summary
  end

  def test_stops_for_a_trial_whose_job_never_got_a_runner_in_its_last_rerun_either
    tried_with(SECOND, [LAST, "failure"], [NO_TEST_RUNNER])

    assert_equal [%w[report 10], true], [[decision.action, decision.run], decision.stops?]
  end

  def test_runs_a_trial_again_whose_job_never_got_a_runner_on_the_first_attempt
    tried_with(SECOND, [1, "failure"], [NO_TEST_RUNNER])

    assert_equal "rerun", decision.action
  end

  def test_runs_a_trial_a_second_time_whose_job_never_got_a_runner_in_the_first_rerun_either
    tried_with(SECOND, [2, "failure"], [NO_TEST_RUNNER])

    assert_equal %w[rerun 10], [decision.action, decision.run]
  end

  def test_counts_a_commit_as_passed_when_a_job_of_another_name_never_got_a_runner
    tried_with(SECOND, [2, "failure"], [NO_LINT_RUNNER])

    assert_tries(THIRD)
  end

  def test_blames_a_job_that_failed_beside_one_that_never_got_a_runner
    tried_with(SECOND, [2, "failure"], [NO_TEST_RUNNER, TEST])

    assert_tries(FIRST)
  end
end
