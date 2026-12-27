# frozen_string_literal: true

require "test_helper"
require "support/connect_winget_test_case"

class WinGetAccountAgainTest < ConnectWinGetTestCase
  def setup
    super
    owner.hub.say(WinGetOwner::HELD, '[{"name":"WINGET_TOKEN"}]')
  end

  def test_keeps_the_secret_that_is_there
    connect(answer: "\n")

    assert_equal [0, false], [status, asked.include?(WinGetOwner::SET)]
  end

  def test_replaces_it_with_another_token
    connect

    assert_equal [0, "a-token"], [status, given]
  end

  def test_needs_a_token_to_make_the_fork
    owner.forked(404)

    assert_refused "acme-bot has no fork of Microsoft's repository yet", answer: "\n"
  end
end
