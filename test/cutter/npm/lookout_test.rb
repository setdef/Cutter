# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm/lookout"
require "support/slow_registry"

class NpmLookoutTest < Minitest::Test
  Package = Data.define(:name) do
    def found(registry) = registry.find(name, "0.4.0")

    def to_s = "#{name} 0.4.0"
  end
  INVOICE = Package.new("invoice")

  def initialize(name)
    super
    @clock = StoppedClock.new(0, [])
  end

  def test_waits_until_npm_serves_the_package
    assert_equal [[], [10, 10]], awaited(20)
  end

  def test_doesnt_pause_for_a_package_that_npm_serves_at_once
    assert_equal [[], []], awaited(0)
  end

  def test_waits_for_a_package_that_npm_shows_after_twenty_five_minutes
    assert_empty awaited(25 * 60).first
  end

  def test_gives_up_after_sixty_minutes
    late, pauses = awaited(Float::INFINITY)

    assert_equal [[INVOICE], 3590], [late, pauses.sum]
  end

  def test_counts_the_time_that_the_looks_take_in_the_sixty_minutes
    awaited(Float::INFINITY, cost: 50)

    assert_includes (60 * 60)..(61 * 60), @clock.now
  end

  private

  def awaited(from, cost: 0)
    [lookout(SlowRegistry.new(from, @clock, cost)).await([INVOICE]), @clock.pauses]
  end

  def lookout(npm)
    patience = Cutter::Patience.new(Cutter::Npm::Lookout::LOOKS, Cutter::Npm::Lookout::PAUSE,
                                    wait: @clock.method(:pause))
    Cutter::Npm::Lookout.new(npm, StringIO.new, patience:, clock: @clock.method(:now))
  end
end
