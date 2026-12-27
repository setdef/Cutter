# frozen_string_literal: true

require "stringio"
require "cutter/rubygems/api"
require "support/rubygems_stand_in"

class RubyGemsApiTestCase < Minitest::Test
  def initialize(name)
    super
    @stand_in = RubyGemsStandIn.new
    @log = StringIO.new
    @api = Cutter::RubyGems::Api.new(@stand_in.url, @log)
  end

  def setup = @stand_in.start

  def teardown = @stand_in.stop

  private

  attr_reader :stand_in, :log, :api

  def assert_refused(message, &)
    assert_equal message, assert_raises(Cutter::RubyGems::Refusal, &).message
  end

  def sent(line) = @stand_in.requests.find { it.line == line }
end
