# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsFactorTest < RubyGemsConnectTestCase
  LINKS = "POST /api/v1/webauthn_verification"

  def setup
    super
    site.says(ConnectedSite::KEY, 401, "You have enabled multifactor authentication but no OTP code provided.")
  end

  def test_sends_the_code_of_an_authenticator_app
    factor(" 123456 ")

    assert_equal([nil, "123456"], site.requests.last(2).map { it.headers["otp"] })
  end

  def test_says_that_the_account_has_no_security_key
    site.says(LINKS, 422, "You don't have any security devices")

    assert_stopped "RubyGems.org answered 422 to #{LINKS}: You don't have any security devices", factor("")
  end

  private

  def factor(typed) = connect(input: Keyboard.typing("ada", "pass word", typed))
end
