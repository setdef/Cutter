# frozen_string_literal: true

require "test_helper"
require "support/canned_build_cop"
require "support/client_test_case"

class GitHubClientAttemptTest < ClientTestCase
  ATTEMPT = "GET #{REPO}/actions/runs/2/attempts/1".freeze

  def test_asks_for_the_attempt_of_the_run_by_its_number
    answer("failure")
    cop.attempt(2, 1)

    assert_equal ATTEMPT, request(0).line
  end

  def test_reads_how_the_attempt_ended
    answer("failure")

    assert_predicate cop.attempt(2, 1), :failed?
  end

  def test_reads_the_attempts_number
    answer("failure")

    assert_equal 1, cop.attempt(2, 1).number
  end

  def test_reads_an_attempt_that_hasnt_finished_as_neither_passed_nor_failed
    answer(nil)

    refute_predicate cop.attempt(2, 1), :counted?
  end

  private

  def answer(conclusion) = stand_in.on(ATTEMPT, CannedBuildCop.ci_run(2, "2" * 40, conclusion:))
end
