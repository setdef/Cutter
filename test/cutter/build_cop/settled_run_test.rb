# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopSettledRunTest < BuildCopTestCase
  ECHO = Class.new { def red_jobs(run, attempt) = [run, attempt] }.new

  def test_reads_the_red_jobs_of_the_attempt_that_judges_it
    first = Cutter::BuildCop::Attempt.new(1, "failure")
    run = Cutter::BuildCop::SettledRun.new(again(2, BROKE, "cancelled"), first, "CI run")

    assert_equal [2, 1], run.red_jobs(ECHO)
  end
end
