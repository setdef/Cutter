# frozen_string_literal: true

require "test_helper"
require "support/pins_landing_test_case"

class PinsLandingTest < PinsLandingTestCase
  def test_raises_the_pins_on_trunk_and_starts_ci_there
    land(pin)

    assert_equal [raised, [%w[ci.yml trunk]]], [trunk.file("README.md"), dispatches.started]
  end

  def test_succeeds_and_says_where_ci_started
    assert_equal [0, "::notice::Raised the pins on trunk, and started ci.yml there\n"], [land(pin), out.string]
  end

  def test_writes_nothing_and_starts_nothing_when_no_pin_needs_raising
    assert_equal [0, [], "::notice::No pin needs raising\n"], [land(raised), dispatches.started, out.string]
    refute_includes trunk.log.join, "github-actions"
  end

  def test_warns_and_succeeds_when_ci_does_not_start
    @dispatches = Dispatches.new("GitHub answered 403 to POST dispatches")

    assert_equal [0, raised], [land(pin), trunk.file("README.md")]
    assert_match(/\A::warning::.*ci.yml did not start on trunk: GitHub answered 403/, out.string)
  end
end
