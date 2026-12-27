# frozen_string_literal: true

require "test_helper"
require "support/npm_registry_test_case"

class NpmRegistryRefusalTest < NpmRegistryTestCase
  def test_raises_when_npm_fails_or_asks_for_another_try
    [429, 500].each { |status| assert_equal "npm answered #{status} to #{EXCHANGE}", refusal("{}", status).message }
  end

  def test_shows_nothing_of_an_answer_it_cant_read
    ["{\"token\":\"short\"", "[]", '{"token":7}'].each do |body|
      assert_equal("npm answered 201 to #{EXCHANGE}", refusal(body, 201).then { it.message + it.cause.to_s })
    end
  end

  private

  def refusal(body, status)
    stand_in.give(EXCHANGE, GitHubStandIn::Answer.new(status, body, {}))
    assert_raises(Cutter::Npm::Refusal) { registry.token("@acme/invoice", "id.token") }
  end
end
