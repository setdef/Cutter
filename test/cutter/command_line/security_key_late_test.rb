# frozen_string_literal: true

require "test_helper"
require "support/security_key_test_case"

class SecurityKeyLateTest < SecurityKeyTestCase
  def test_gives_up_after_two_minutes
    assert_equal 120, waited("pending").sum
  end

  def test_stops_once_the_link_has_expired
    assert_equal [3], waited("expired")
  end

  private

  def waited(status)
    stands(status)
    assert_raises(Cutter::CommandLine::Refusal, Cutter::CommandLine::SecurityKey::LATE) { key { nil }.code }
    naps
  end
end
