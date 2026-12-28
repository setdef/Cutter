# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountChannelTest < NpmChannelTestCase
  def test_has_npm_trust_the_workflow_in_its_environment
    npm_has("invoice" => "1.0.0")
    connect("invoice", environment: "registries")

    assert_includes asked, "trust github invoice --repository acme/invoice --file ci.yml --environment registries " \
                           "--allow-publish --yes"
  end

  def test_trusts_no_workflow_for_a_package_whose_placeholder_npm_refused
    npm_has("invoice" => nil)
    npm_says("publish" => [{ "code" => "E403", "summary" => "403 Forbidden" }])

    assert_equal ["invoice: npm says: 403 Forbidden"], connect("invoice")
    assert_empty asked.grep(/\Atrust/)
  end

  def test_goes_on_to_the_next_package_after_a_request_that_failed
    npm_has("invoice" => "1.0.0", "receipt" => "1.0.0")
    stand_in.on("GET /invoice?write=true", {}, 503)

    assert_equal ["invoice: npm answered 503 to GET /invoice?write=true", "receipt: npm trusts ci.yml to publish it"],
                 connect("invoice", "receipt")
  end
end
