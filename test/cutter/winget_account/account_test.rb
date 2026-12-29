# frozen_string_literal: true

require "test_helper"
require "cutter/winget_account/account"
require "cutter/winget_account/given"
require "support/client_test_case"

class WinGetAccountAccountTest < ClientTestCase
  FORK = "GET /repos/acme-bot/winget-pkgs"
  MADE = "POST /repos/microsoft/winget-pkgs/forks"

  def setup
    super
    stand_in.on(FORK, {}, 404)
    stand_in.on(MADE)
  end

  def test_forks_the_default_branch_alone_and_waits_for_it
    account = account(->(_) { stand_in.on(FORK) })
    account.fork

    assert_equal [{ "default_branch_only" => true }, true],
                 [stand_in.requests.find { it.line == MADE }.json, account.fork?]
  end

  def test_gives_up_on_a_fork_that_never_comes
    failure = assert_raises(Cutter::Unpublishable) { account(->(_) {}).fork }

    assert_equal "GitHub hasn't made the fork yet; run this again", failure.message
  end

  private

  def account(wait)
    given = Cutter::WinGetAccount::Given.new(connection) { connection }
    Cutter::WinGetAccount::Account.new("acme-bot", given, patience: Cutter::Patience.new(2, 0, wait:))
  end
end
