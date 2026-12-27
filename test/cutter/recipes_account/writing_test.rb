# frozen_string_literal: true

require "test_helper"
require "json"
require "support/connect_recipes_test_case"

class RecipesWritingTest < ConnectRecipesTestCase
  WRITE = "api --method PUT repos/acme/homebrew-tap/contents/Formula/invoice.rb --input -"

  def test_writes_the_formula
    connect
    body = JSON.parse(hub.given(WRITE))

    assert_equal "invoice 1.2.0", body.fetch("message")
    assert_match(/\Aclass Invoice < Formula$/, body.fetch("content").unpack1("m"))
  end
end
