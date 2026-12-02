# frozen_string_literal: true

module HeldFailures
  def hold_failed_on(attempt, *jobs)
    hold(runs: [attempted(2, BuildCopTestCase::BROKE, Cutter::BuildCop::Attempt.new(attempt, "failure")),
                ci_run(1, BuildCopTestCase::PASSED, "success")],
         jobs: @held.fetch(:jobs).merge(2 => jobs))
  end

  def hold_stranded(*jobs) = hold_failed_on(3, *jobs)
end
