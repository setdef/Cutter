# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/watch"
require "support/fake_timer"
require "support/fake_watch"

class BuildCopWatchTest < Minitest::Test
  INTERVAL = Cutter::BuildCop::Watch::INTERVAL
  LIMIT = Cutter::BuildCop::Watch::LIMIT

  def initialize(name)
    super
    @timer = FakeTimer.new(LIMIT)
  end

  def test_answers_the_run_once_it_ends_pausing_between_looks
    run = FakeWatch.run(7)
    github = FakeWatch.new(ends: { 7 => 3 })

    assert_equal [run, [7, 7, 7], [INTERVAL, INTERVAL]], [watch([run], github), github.looks, @timer.pauses]
  end

  def test_answers_whichever_run_ends_first
    trial = FakeWatch.run(8, "bisect/#{'a' * 40}")

    assert_equal trial, watch([FakeWatch.run(7), trial], FakeWatch.new(ends: { 8 => 2 }))
  end

  def test_answers_nil_when_no_run_ends_within_the_limit
    github = FakeWatch.new

    assert_equal [nil, LIMIT], [watch([FakeWatch.run(7)], github), @timer.pauses.sum]
  end

  def test_looks_once_more_at_the_limit
    github = FakeWatch.new(ends: { 7 => (LIMIT / INTERVAL) + 1 })

    assert_equal 7, watch([FakeWatch.run(7)], github)&.id
  end

  private

  def watch(runs, github) = Cutter::BuildCop::Watch.new(runs, @timer).ended(github)
end
