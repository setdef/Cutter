# frozen_string_literal: true

require "test_helper"
require "uri"
require "cutter/rubygems/account"
require "support/rubygems_api_test_case"

class RubyGemsAccountTest < RubyGemsApiTestCase
  KEY = "POST /api/v1/api_key"

  def initialize(name)
    super
    @account = Cutter::RubyGems::Account.new(api, "ada", "pass: word")
  end

  def setup
    super
    stand_in.says(KEY, 200, "rubygems_0a1b")
  end

  def test_asks_for_a_key_that_can_push_and_trust_and_lasts_ten_minutes
    @account.key(now: Time.utc(2026, 12, 27, 11, 55))

    assert_equal({ "name" => "cutter connect", "push_rubygem" => "true", "configure_trusted_publishers" => "true",
                   "expires_at" => "2026-12-27T12:05:00Z" }, URI.decode_www_form(sent(KEY).body).to_h)
  end

  def test_signs_in_with_the_name_and_the_password_and_no_code
    @account.key

    assert_equal ["Basic #{['ada:pass: word'].pack('m0')}", nil],
                 sent(KEY).headers.values_at("authorization", "otp")
  end

  def test_sends_the_code_of_a_second_factor_when_rubygems_wants_one
    stand_in.says(KEY, 401, "You have enabled multifactor authentication but no OTP code provided.")

    assert_raises(Cutter::RubyGems::Refusal) { @account.key { "123456" } }
    assert_equal [nil, "123456"], codes
  end

  def test_shows_no_password_in_the_log_or_when_something_inspects_it
    @account.key

    assert_equal ["Cutter: POST #{stand_in.url}/api/v1/api_key\n", "#<Cutter::RubyGems::Account>"],
                 [log.string, @account.inspect]
  end

  private

  def codes = stand_in.requests.map { it.headers["otp"] }
end
