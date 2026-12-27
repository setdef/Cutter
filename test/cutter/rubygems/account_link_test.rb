# frozen_string_literal: true

require "test_helper"
require "cutter/rubygems/account"
require "support/rubygems_api_test_case"

class RubyGemsAccountLinkTest < RubyGemsApiTestCase
  LINKS = "POST /api/v1/webauthn_verification"

  def test_gives_the_link_that_asks_for_a_security_key
    stand_in.says(LINKS, 200, "https://rubygems.org/webauthn_verification/tok\n")

    assert_equal "https://rubygems.org/webauthn_verification/tok", link
  end

  def test_refuses_an_answer_that_holds_no_link
    stand_in.says(LINKS, 200, "<html>Sign in to the network</html>")

    assert_refused("RubyGems.org answered 200 to #{LINKS}: the answer is no link Cutter can read") { link }
  end

  private

  def link = Cutter::RubyGems::Account.new(api, "ada", "pass word").link
end
