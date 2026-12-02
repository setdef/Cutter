# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectCanceledTest < BisectTestCase
  def test_runs_the_failed_jobs_of_a_trial_again_when_its_rerun_was_canceled
    canceled_after_failing(2)

    assert_equal %w[rerun 10], [decision.action, decision.run]
  end

  def test_reports_a_trial_whose_reruns_never_ran_the_jobs
    canceled_after_failing(3)

    assert_equal [%w[report 10], true, "(on `#{BRANCHES.fetch(SECOND)}`, which tests #{SECOND.short})"],
                 [[decision.action, decision.run], decision.stops?, decision.summary[/\(on [^)]*\)/]]
  end

  def test_counts_a_commit_whose_failed_jobs_passed_on_the_rerun_as_passed
    tried_with(SECOND, [2, "success"], [])

    assert_tries(THIRD)
  end

  def test_runs_the_failed_jobs_again_when_the_parent_of_the_first_commit_failed_once
    failing(SECOND)
    failing(FIRST)
    tried_with(PARENT, [1, "failure"])

    assert_equal %w[rerun 12], [decision.action, decision.run]
  end

  private

  def canceled_after_failing(attempts)
    # The trial's first attempt failed, and each attempt after it was canceled,
    # as a newer push cancels a rerun that waits.
    canceled = (2...attempts).to_h { [[10, it], Cutter::BuildCop::Attempt.new(it, "cancelled")] }
    hold(attempts: { [10, 1] => Cutter::BuildCop::Attempt.new(1, "failure"), **canceled })
    tried(SECOND, attempted(10, SECOND, Cutter::BuildCop::Attempt.new(attempts, "cancelled")))
  end
end
