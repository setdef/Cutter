# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"

class BuildCopPerPushApartTest < PerPushTestCase
  # An advisory fails `audit` in the parent's run too, in which `test` passed.
  AUDIT = Cutter::BuildCop::RedJob.new("audit", :failed, BuildCopClock::LATELY)

  def initialize(name)
    super
    pushes(again(12, BROKE, "failure"), again(11, PASSED, "failure"), ci_run(10, BEFORE, "success"))
    hold_jobs(12 => [AUDIT, TEST], 11 => [AUDIT], 18 => [AUDIT])
    @tried = { "bisect/#{PASSED.sha}" => [ci_run(19, PASSED, "success")],
               "bisect/#{BEFORE.sha}" => [again(18, BEFORE, "failure")] }
    hold(passed: { 10 => %w[audit test] })
  end

  def test_reverts_the_commit_that_broke_a_job_that_passed_in_its_parents_run
    assert_equal ["revert", BROKE.sha, "12"], outputs
  end

  def test_reports_the_parents_run_when_the_commit_broke_nothing_more
    hold_jobs(12 => [AUDIT], 11 => [AUDIT], 18 => [AUDIT])

    assert_equal ["report", PASSED.sha, "11"], outputs
  end
end
