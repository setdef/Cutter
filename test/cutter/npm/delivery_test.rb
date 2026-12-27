# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm/delivery"
require "cutter/npm/listed"

class NpmDeliveryTest < Minitest::Test
  # npm that serves a package from the look `from` on.
  Slow = Struct.new(:from, :looks) do
    def find(_name, _version)
      self.looks += 1
      Cutter::Npm::Listed.new(looks < from ? {} : { "version" => "0.4.0" })
    end
  end
  Package = Data.define(:name) do
    def found(registry) = registry.find(name, "0.4.0")

    def to_s = "#{name} 0.4.0"
  end
  INVOICE = Package.new("invoice")

  def initialize(name)
    super
    @pauses = []
  end

  def test_waits_until_npm_serves_the_package
    assert_equal [nil, [5, 5]], awaited(3)
  end

  def test_doesnt_pause_for_a_package_that_npm_serves_at_once
    assert_equal [nil, []], awaited(1)
  end

  def test_gives_up_after_five_minutes
    problem, pauses = awaited(Float::INFINITY)

    assert_equal ["npm took invoice 0.4.0, and doesn't serve it yet", 295], [problem, pauses.sum]
  end

  private

  def awaited(from)
    patience = Cutter::Patience.new(Cutter::Npm::Delivery::LOOKS, Cutter::Npm::Delivery::PAUSE,
                                    wait: ->(seconds) { @pauses << seconds })
    delivery = Cutter::Npm::Delivery.new(Slow.new(from, 0), nil, nil, patience:)
    [delivery.await(INVOICE), @pauses]
  end
end
