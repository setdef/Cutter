# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm_account/login"
require "support/fake_shell"

class NpmAccountLoginTest < Minitest::Test
  GIVEN_BACK = lambda do |answer|
    err = StringIO.new
    Cutter::NpmAccount::Login.new(FakeShell.new({ "logout" => [answer] }), err).give_back
    err.string
  end

  def test_knows_a_person_whom_npm_knows
    assert Cutter::NpmAccount::Login.there?(FakeShell.new)
  end

  def test_knows_a_stranger_by_npms_codes
    %w[ENEEDAUTH E401].each do |code|
      refute Cutter::NpmAccount::Login.there?(FakeShell.new({ "whoami" => [{ "code" => code }] })), code
    end
  end

  def test_stops_when_npm_fails_to_tell
    error = assert_raises(Cutter::CommandLine::Refusal) do
      Cutter::NpmAccount::Login.there?(FakeShell.new({ "whoami" => [{ "code" => "E500", "summary" => "500" }] }))
    end

    assert_equal "can't tell whether you are logged in to npm: npm says: 500", error.message
  end

  def test_stops_when_the_person_doesnt_log_in
    login = Cutter::NpmAccount::Login.new(FakeShell.new({ "login" => [false] }), StringIO.new)

    assert_raises(Cutter::CommandLine::Refusal) { login.start }
  end

  def test_says_that_it_logged_the_person_out
    assert_equal "You are logged out of npm again.\n", GIVEN_BACK.call("")
  end

  def test_says_where_to_end_a_login_that_npm_didnt_end
    assert_equal "#{Cutter::NpmAccount::Login::LEFT}\n", GIVEN_BACK.call({ "code" => "E500" })
  end

  def test_says_nothing_of_a_login_that_never_was
    assert_empty GIVEN_BACK.call({ "code" => "ENEEDAUTH" })
  end
end
