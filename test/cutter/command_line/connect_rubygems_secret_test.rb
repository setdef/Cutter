# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsSecretTest < RubyGemsConnectTestCase
  SECRETS = ["pass word", "rubygems_0a1b", ["ada:pass word"].pack("m0")].freeze

  def test_reads_the_password_without_showing_it
    keyboard = Keyboard.typing("ada", "pass word")
    connect(input: keyboard)

    assert_equal ["pass word"], keyboard.hidden
  end

  def test_shows_neither_the_password_nor_the_key_whatever_happens
    site.says(ConnectedSite::PUSH, 500, "Oh no")
    said = connect("--debug").to_h.values.join

    assert_empty(SECRETS.select { said.include?(it) })
  end

  def test_shows_nothing_of_an_answer_that_it_cant_read_a_key_in
    site.says(ConnectedSite::KEY, 200, "key: rubygems_0a1b")

    assert_stopped "RubyGems.org answered 200 to #{ConnectedSite::KEY}: the answer holds no key Cutter can read",
                   connect
  end
end
