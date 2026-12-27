# frozen_string_literal: true

require "stringio"
require "support/rubygems_stand_in"

class SiteTestCase < Minitest::Test
  def initialize(name)
    super
    @stand_in = RubyGemsStandIn.new
    @log = StringIO.new
  end

  def setup = @stand_in.start

  def teardown = @stand_in.stop

  private

  attr_reader :stand_in, :log
end
