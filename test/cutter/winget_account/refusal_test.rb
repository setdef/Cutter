# frozen_string_literal: true

require "test_helper"
require "support/connect_winget_test_case"

class WinGetAccountRefusalTest < ConnectWinGetTestCase
  def test_refuses_an_account_that_can_write_to_the_project
    owner.allows("push" => true)

    assert_refused "acme-bot can write to acme/invoice, and so could whoever has the token"
  end

  def test_refuses_the_token_of_another_account
    owner.knows("kim", "public_repo")

    assert_refused "that token is one of kim, and .config/cutter.yml gives the account acme-bot"
  end

  def test_refuses_a_token_that_reaches_more
    owner.knows("acme-bot", "public_repo, workflow")

    assert_refused "that token has the scopes public_repo, workflow; make a classic one with public_repo alone"
  end

  def test_refuses_a_token_of_another_kind
    owner.knows("acme-bot", "")

    assert_refused "that token has no scope; make a classic one"
  end

  def test_refuses_no_token = assert_refused("it got no token", answer: "\n")

  def test_refuses_packages = assert_refused("connect winget takes no package", "Acme.Invoice")
end
