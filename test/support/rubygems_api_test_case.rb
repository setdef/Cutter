# frozen_string_literal: true

require "cutter/rubygems/api"
require "support/site_test_case"

class RubyGemsApiTestCase < SiteTestCase
  def initialize(name)
    super
    @api = Cutter::RubyGems::Api.new(stand_in.url, log)
  end

  private

  attr_reader :api

  def assert_refused(message, &)
    assert_equal message, assert_raises(Cutter::RubyGems::Refusal, &).message
  end

  def sent(line) = stand_in.requests.find { it.line == line }
end
