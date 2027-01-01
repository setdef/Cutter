# frozen_string_literal: true

require "test_helper"
require "support/rubygems_host_test_case"

class RubyGemsHostExchangeTest < RubyGemsHostTestCase
  def test_exchanges_the_id_token_for_a_key
    stand_in.on(EXCHANGE, { "rubygems_api_key" => "rubygems_key" }, 201)

    assert_equal "rubygems_key", given_key
  end

  def test_sends_the_id_token_as_json
    stand_in.on(EXCHANGE, { "rubygems_api_key" => "rubygems_key" }, 201)
    host.key("id.token")
    request = stand_in.requests.first

    assert_equal [{ "jwt" => "id.token" }, "application/json"], [request.json, request.headers["content-type"]]
  end

  def test_gives_the_status_alone_when_rubygems_refuses_the_exchange
    stand_in.on(EXCHANGE, { "errors" => "id.token" }, 404)

    assert_equal "RubyGems.org answered 404 to #{EXCHANGE}",
                 assert_raises(Cutter::RubyGems::Refusal) { given_key }.message
  end

  def test_refuses_an_answer_to_the_exchange_that_holds_no_key
    said = ["<html></html>", "[]", "{}", '{"rubygems_api_key":7}'].map { refusal(it).message }

    assert_equal ["RubyGems.org answered 201 to #{EXCHANGE}: the answer holds no key Cutter can read"], said.uniq
  end

  def test_shows_nothing_of_an_answer_it_cant_read
    refute_includes refusal('{"rubygems_api_key":"rubygems_key"').full_message, "rubygems_key"
  end

  private

  def given_key = host.key("id.token").key

  def refusal(answer)
    stand_in.says(EXCHANGE, 201, answer)
    assert_raises(Cutter::RubyGems::Refusal) { given_key }
  end
end
