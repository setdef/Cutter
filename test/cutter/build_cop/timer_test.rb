# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/timer"

class BuildCopTimerTest < Minitest::Test
  def test_isnt_over_before_its_seconds_have_passed
    refute_predicate Cutter::BuildCop::Timer.new(60), :over?
  end

  def test_is_over_once_its_seconds_have_passed
    assert_predicate Cutter::BuildCop::Timer.new(0.01).tap { it.pause(0.02) }, :over?
  end

  def test_pauses_and_answers_nil
    assert_nil Cutter::BuildCop::Timer.new(0).pause(0)
  end
end
