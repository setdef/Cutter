# frozen_string_literal: true

require "test_helper"
require "uri"
require "cutter/rubygems/account"
require "support/rubygems_api_test_case"

class RubyGemsAccountExpiryTest < RubyGemsApiTestCase
  KEY = "POST /api/v1/api_key"
  Clock = Struct.new(:now)

  def setup
    super
    stand_in.says(KEY, 401, "You have enabled multifactor authentication but no OTP code provided.")
  end

  def test_asks_for_a_key_that_lasts_ten_minutes
    assert_equal "2027-01-01T12:10:00Z", expiry_after_a_code_that_took(0)
  end

  def test_starts_the_keys_ten_minutes_once_the_person_has_given_the_code
    assert_equal "2027-01-01T12:11:30Z", expiry_after_a_code_that_took(90)
  end

  private

  def expiry_after_a_code_that_took(seconds)
    clock = Clock.new(Time.utc(2027, 1, 1, 12))
    # The stand-in wants a code every time, so the key is refused in the end.
    assert_raises(Cutter::RubyGems::Refusal) { ask(clock, seconds) }
    URI.decode_www_form(stand_in.requests.last.body).to_h["expires_at"]
  end

  def ask(clock, seconds)
    Cutter::RubyGems::Account.new(api, "ada", "pass").key(clock:) do
      clock.now += seconds
      "123456"
    end
  end
end
