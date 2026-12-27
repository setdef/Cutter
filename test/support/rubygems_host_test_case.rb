# frozen_string_literal: true

require "cutter/rubygems/host"
require "support/rubygems_api_test_case"

class RubyGemsHostTestCase < RubyGemsApiTestCase
  EXCHANGE = "POST /api/v1/oidc/trusted_publisher/exchange_token"
  PUSH = "POST /api/v1/gems"

  private

  def host = Cutter::RubyGems::Host.new(api)
end
