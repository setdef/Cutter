# frozen_string_literal: true

require "support/build_cop_test_case"

class BuildCopAttemptTestCase < BuildCopTestCase
  # Trunk passed on the first commit, and the run for the second ended with
  # its first attempt failed and a later attempt canceled, as a newer push
  # cancels a rerun that waits, so the run's own conclusion says canceled. A
  # run may have had three attempts, the last two canceled.
  FAILED_FIRST = Cutter::BuildCop::Attempt.new(1, "failure")
  CANCELED_FIRST = Cutter::BuildCop::Attempt.new(1, "cancelled")
  CANCELED_SECOND = Cutter::BuildCop::Attempt.new(2, "cancelled")
  SECOND_FAILED = Cutter::BuildCop::Attempt.new(2, "failure")
  CANCELED_THIRD = Cutter::BuildCop::Attempt.new(3, "cancelled")

  def initialize(name)
    super
    after(again(2, BROKE, "cancelled"), [2, 1] => FAILED_FIRST)
  end

  private

  def after(run, attempts) = hold(runs: [run, ci_run(1, PASSED, "success")], attempts:)

  def after_two_canceled_reruns
    after(attempted(2, BROKE, CANCELED_THIRD), [2, 2] => CANCELED_SECOND, [2, 1] => FAILED_FIRST)
  end
end
