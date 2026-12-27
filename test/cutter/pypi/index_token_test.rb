# frozen_string_literal: true

require "test_helper"
require "support/pypi_index_test_case"

class PyPIIndexTokenTest < PyPIIndexTestCase
  MINT = "POST /_/oidc/mint-token"

  def test_trades_githubs_token_for_one_of_pypis
    stand_in.on(MINT, { "success" => true, "token" => "pypi-token" })

    assert_equal ["pypi-token", { "token" => "id.token" }], [index.token("id.token"), JSON.parse(sent(MINT).body)]
  end

  def test_gives_pypis_code_for_a_refusal_and_nothing_else_of_its_answer
    stand_in.on(MINT, { "errors" => [{ "code" => "invalid-publisher", "description" => "id.token" }] }, 422)

    assert_refused("PyPI answered 422 to #{MINT}: invalid-publisher") { index.token("id.token") }
  end

  def test_refuses_an_answer_that_holds_no_token
    stand_in.on(MINT, { "success" => true })

    assert_refused("PyPI answered 200 to #{MINT}") { index.token("id.token") }
  end
end
