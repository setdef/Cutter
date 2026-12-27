# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsSignInTest < RubyGemsConnectTestCase
  def test_refuses_to_run_without_a_terminal
    assert_stopped "it asks for your RubyGems.org password, and standard input is no terminal; run it in one",
                   connect(input: StringIO.new("ada\npass word\n"))
  end

  def test_stops_when_the_person_answers_nothing
    assert_stopped "it got no answer", connect(input: Keyboard.typing("ada"))
  end

  def test_stops_when_rubygems_refuses_the_password
    site.says(ConnectedSite::KEY, 401, "HTTP Basic: Access denied.")

    assert_stopped "RubyGems.org answered 401 to #{ConnectedSite::KEY}: HTTP Basic: Access denied.", connect
  end
end
