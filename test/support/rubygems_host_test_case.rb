# frozen_string_literal: true

require "stringio"
require "cutter/rubygems/api"
require "cutter/rubygems/host"
require "support/rubygems_stand_in"

class RubyGemsHostTestCase < Minitest::Test
  EXCHANGE = "POST /api/v1/oidc/trusted_publisher/exchange_token"
  PUSH = "POST /api/v1/gems"

  def initialize(name)
    super
    @stand_in = RubyGemsStandIn.new
    @log = StringIO.new
    @host = Cutter::RubyGems::Host.new(Cutter::RubyGems::Api.new(@stand_in.url, @log))
  end

  def setup = @stand_in.start

  def teardown = @stand_in.stop

  private

  attr_reader :stand_in, :log, :host
end
