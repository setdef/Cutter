# frozen_string_literal: true

module HeldFailures
  def hold_jobs(jobs) = hold(jobs: @held.fetch(:jobs).merge(jobs))

  def hold_failed_on(attempt, *jobs)
    hold(runs: [attempted(2, BuildCopTestCase::BROKE, Cutter::BuildCop::Attempt.new(attempt, "failure")),
                ci_run(1, BuildCopTestCase::PASSED, "success")],
         jobs: @held.fetch(:jobs).merge(2 => jobs))
  end

  def hold_never_started(**held)
    # The branch's newest CI run, which GitHub couldn't start, so it ended
    # `failure` with no jobs, after a run that passed.
    hold(runs: [ci_run(2, BuildCopTestCase::BROKE, "failure"), ci_run(1, BuildCopTestCase::PASSED, "success")],
         jobs: { 2 => [] }, **held)
  end

  def hold_stranded(*jobs)
    # A run that has had every rerun GitHub allows, which no clock changes.
    hold_failed_on(Cutter::BuildCop::RunnerWait::RERUNS + 1, *jobs)
  end
end
