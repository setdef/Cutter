# frozen_string_literal: true

require "test_helper"
require "support/fake_timer"
require "support/proven_runs"

class ProvingRunJobsTest < Minitest::Test
  WHERE = "run [5](#{ProvenRuns::URL}/5) of ci.yml at the parent, 3e1d2c4".freeze
  TIMER = FakeTimer.new(0)

  def test_judges_the_newest_run
    jobs = { 5 => ProvenRuns.green, 6 => [Cutter::Job.new(2, "test", "cancelled")] }

    assert_equal "test did not pass in run [6](#{ProvenRuns::URL}/6) of ci.yml at the parent, 3e1d2c4",
                 ProvenRuns.found(TIMER, [[[5], [6]]], jobs)
  end

  def test_counts_a_skipped_and_a_neutral_job_as_passed
    assert_equal 5, ProvenRuns.found_with(TIMER, "push gems" => "skipped", "audit" => "neutral").id
  end

  def test_says_a_run_with_no_job_proves_nothing
    assert_equal "#{WHERE} has no job", ProvenRuns.found(TIMER, [[[5]]], 5 => [])
  end

  def test_names_every_job_that_didnt_pass
    found = ProvenRuns.found_with(TIMER, "test" => "failure", "lint" => "cancelled")

    assert_equal "test and lint did not pass in #{WHERE}", found
  end
end
