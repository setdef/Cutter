# frozen_string_literal: true

require "test_helper"
require "support/fake_timer"
require "support/proven_runs"

class ProvingRunTest < Minitest::Test
  WHERE = "run [5](#{ProvenRuns::URL}/5) of ci.yml at the parent, 3e1d2c4".freeze

  def initialize(name)
    super
    @timer = FakeTimer.new(Cutter::ProvingRun::LIMIT)
  end

  def test_gives_the_run_once_every_job_passed
    assert_equal 5, found([[[5]]], 5 => ProvenRuns.green).id
  end

  def test_waits_while_the_run_goes
    found([[[5, { status: "in_progress" }]], [[5, { status: "queued" }]], [[5]]], 5 => ProvenRuns.green)

    assert_equal [15, 15], @timer.pauses
  end

  def test_says_the_run_still_went_once_the_wait_is_over
    @timer = FakeTimer.new(30)

    assert_equal "#{WHERE} was still going after 15 minutes", found([[[5, { status: "in_progress" }]]])
  end

  def test_counts_no_run_of_a_pull_request
    assert_equal "ci.yml has no run for a push or a dispatch of the parent, 3e1d2c4",
                 found([[[7, { event: "pull_request" }]]]).to_s
  end

  def test_counts_a_run_started_by_a_dispatch
    assert_equal 8, found([[[8, { event: "workflow_dispatch" }]]], 8 => ProvenRuns.green).id
  end

  private

  def found(...) = ProvenRuns.found(@timer, ...)
end
