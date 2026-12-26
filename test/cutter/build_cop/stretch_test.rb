# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/stretch"

class BuildCopStretchTest < Minitest::Test
  NOON = Time.utc(2026, 12, 2, 12, 0, 0)
  # A stretch from one second to another, counted from noon.
  BETWEEN = ->(from, to) { Cutter::BuildCop::Stretch.new(NOON + from, NOON + to) }

  def test_is_beside_one_that_starts_before_it_ends
    assert BETWEEN[0, 60].beside?(BETWEEN[59, 90])
  end

  def test_is_beside_one_that_runs_within_it
    assert BETWEEN[0, 60].beside?(BETWEEN[10, 20])
  end

  def test_isnt_beside_one_that_starts_as_it_ends
    refute BETWEEN[0, 60].beside?(BETWEEN[60, 90])
  end

  def test_isnt_beside_one_that_ended_as_it_starts
    refute BETWEEN[60, 90].beside?(BETWEEN[0, 60])
  end

  def test_isnt_beside_one_with_no_start_or_no_end
    without = [Cutter::BuildCop::Stretch.new(nil, NOON + 30), Cutter::BuildCop::Stretch.new(NOON, nil)]

    refute(without.any? { BETWEEN[0, 60].beside?(it) })
  end
end
