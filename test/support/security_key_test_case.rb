# frozen_string_literal: true

require "cutter/command_line/security_key"
require "cutter/rubygems/account"
require "support/rubygems_api_test_case"

class SecurityKeyTestCase < RubyGemsApiTestCase
  STATUS = "GET /api/v1/webauthn_verification/tok/status.json"

  def initialize(name)
    super
    @err = StringIO.new
    @naps = []
  end

  def setup
    super
    stand_in.says("POST /api/v1/webauthn_verification", 200, "https://rubygems.org/webauthn_verification/tok")
  end

  private

  attr_reader :err, :naps

  def stands(status, code = nil) = stand_in.on(STATUS, { "status" => status, "code" => code })

  def key(&meanwhile)
    account = Cutter::RubyGems::Account.new(api, "ada", "pass word")
    nap = ->(seconds) { meanwhile.call(@naps << seconds) }
    Cutter::CommandLine::SecurityKey.new(account, @err, nap:)
  end
end
