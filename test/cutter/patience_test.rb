# frozen_string_literal: true

require "test_helper"
require "cutter/patience"

class PatienceTest < Minitest::Test
  def initialize(name)
    super
    @waits = []
  end

  def test_gives_what_the_first_look_finds_without_a_wait
    assert_equal ["found", []], [sought(["found"]), @waits]
  end

  def test_waits_between_two_looks
    assert_equal ["found", [5, 5]], [sought([nil, nil, "found"]), @waits]
  end

  def test_gives_nil_once_it_has_looked_as_often_as_it_may
    assert_equal [nil, [5, 5]], [sought([nil, nil, nil, "late"]), @waits]
  end

  private

  def sought(finds) = Cutter::Patience.new(3, 5, wait: ->(seconds) { @waits << seconds }).seek { finds.shift }
end
