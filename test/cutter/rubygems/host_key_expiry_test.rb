# frozen_string_literal: true

require "test_helper"
require "support/rubygems_host_test_case"

class RubyGemsHostKeyExpiryTest < RubyGemsHostTestCase
  def test_gives_the_time_the_key_expires
    assert_equal Time.utc(2027, 1, 1, 12, 15), expiry({ "expires_at" => "2027-01-01T12:15:00.000Z" })
  end

  def test_gives_no_time_for_an_answer_without_one_it_can_read
    times = [{}, { "expires_at" => 900 }, { "expires_at" => "in a while" }].map { expiry(it) }

    assert_equal [nil, nil, nil], times
  end

  def test_shows_nothing_of_the_key_when_inspected
    give_a_key

    refute_includes host.key("id.token").inspect, "rubygems_key"
  end

  private

  def expiry(time)
    give_a_key(time)
    host.key("id.token").expires_at
  end

  def give_a_key(more = {}) = stand_in.on(EXCHANGE, { "rubygems_api_key" => "rubygems_key" }.merge(more), 201)
end
