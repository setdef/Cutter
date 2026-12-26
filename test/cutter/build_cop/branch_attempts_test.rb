# frozen_string_literal: true

require "test_helper"
require "support/build_cop_attempt_test_case"

class BuildCopBranchAttemptsTest < BuildCopAttemptTestCase
  def test_judges_a_run_by_its_attempt_that_failed_when_a_later_attempt_was_canceled
    @tried = TRYING

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. A failed job could be flaky, so the build cop runs its " \
                 "failed jobs again: test.", decision.summary
  end

  def test_judges_a_run_by_its_attempt_that_failed_when_a_later_attempt_hasnt_finished
    after(again(2, BROKE, nil), [2, 1] => FAILED_FIRST)

    assert_equal "none", decision.action
  end

  def test_counts_a_run_whose_finished_attempts_were_all_canceled_as_neither
    after(again(2, BROKE, "cancelled"), [2, 1] => CANCELED_FIRST)

    assert_equal ["none", "**trunk**: trunk is green: CI run [1](#{PAGE}/1) passed on #{PASSED.short}, so there is " \
                          "nothing to do."], [decision.action, decision.summary]
  end

  def test_passes_over_a_run_whose_finished_attempts_were_all_canceled_to_the_run_before_it
    hold(runs: [again(3, PASSED, "cancelled"), *RUNS], attempts: { [3, 1] => CANCELED_FIRST })

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end
end
