# frozen_string_literal: true

require "test_helper"
require "support/npm_registry_test_case"

class NpmRegistryTokenTest < NpmRegistryTestCase
  def test_exchanges_the_id_token_for_a_token_of_the_package
    stand_in.on(EXCHANGE, { "token" => "short" }, 201)

    assert_equal ["short", "Bearer id.token"],
                 [registry.token("@acme/invoice", "id.token", &:itself),
                  stand_in.requests.first.headers["authorization"]]
  end

  def test_gives_no_token_when_npm_doesnt_trust_the_workflow
    [400, 401, 403, 404].each do |status|
      stand_in.on(EXCHANGE, { "message" => "no" }, status)

      assert_nil registry.token("@acme/invoice", "id.token"), status
    end
  end
end
