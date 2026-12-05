# frozen_string_literal: true

require "test_helper"
require "support/git_itself"
require "support/pin_text"
require "support/pins_run"

class LandPinsTest < Minitest::Test
  include PinText

  BOT = "<github-actions[bot]> <41898282+github-actions[bot]@users.noreply.github.com>"

  def initialize(name)
    super
    @path = ENV.fetch("PATH")
  end

  def setup = ENV["PATH"] = GitItself.first_in(@path)

  def teardown = ENV["PATH"] = @path

  def test_raises_the_pins_on_trunk_and_starts_ci_there
    run = PinsRun.of(pin)

    assert_equal [0, raised, [PinsRun::DISPATCH]], [run.status, run.readme, run.requests]
    assert_equal ["docs: raise the pins to v0.3.0 #{BOT}"], run.log.first(1)
  end

  def test_never_writes_the_token_in_its_output
    refute_includes PinsRun.of(pin).output, "secret-token"
  end

  def test_starts_nothing_when_no_pin_needs_raising
    run = PinsRun.of(raised)

    assert_equal [0, []], [run.status, run.requests]
  end
end
