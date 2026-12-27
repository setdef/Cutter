# frozen_string_literal: true

require "cutter/rubygems/host"
require "support/site_test_case"

class RubyGemsHostTestCase < SiteTestCase
  EXCHANGE = "POST /api/v1/oidc/trusted_publisher/exchange_token"
  PUSH = "POST /api/v1/gems"

  private

  def host = Cutter::RubyGems::Host.new(stand_in.url, log)
end
