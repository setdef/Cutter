# frozen_string_literal: true

require "test_helper"
require "json"
require "cutter/github/app"
require "support/app_key"

class GitHubAppTest < Minitest::Test
  NOW = Time.utc(2026, 12, 2, 9, 30)
  Clock = Data.define(:now)
  WRONG = "the app-private-key secret is no RSA private key in PEM form"

  def initialize(name)
    super
    @clock = Clock.new(NOW)
  end

  def test_signs_a_json_web_token_of_the_app_that_github_takes_for_10_minutes_at_most
    issued = NOW.to_i

    claims = { "iat" => issued - 60, "exp" => issued + 300, "iss" => "1234" }

    assert_equal [{ "alg" => "RS256", "typ" => "JWT" }, claims, true], AppKey.decoded(app.signed)
  end

  def test_signs_nothing_with_a_key_that_is_no_rsa_private_key
    assert_equal WRONG, assert_raises(Cutter::GitHub::Error) { app("1234", "not a key").signed }.message
  end

  def test_has_no_problem_and_no_app_without_an_id_or_a_key
    app = app("", "")

    assert_equal [nil, false], [app.problem, app.given?]
  end

  def test_has_a_problem_with_an_id_and_no_key
    assert_equal "the app-id input is set, but the build cop got no app-private-key secret", app("1234", "").problem
  end

  def test_has_a_problem_with_a_key_and_no_id
    assert_equal "the build cop got an app-private-key secret, but the app-id input is empty", app("", AppKey::PEM).problem
  end

  def test_has_a_problem_with_a_key_that_is_no_rsa_private_key
    ["not a key", OpenSSL::PKey::EC.generate("prime256v1").to_pem, AppKey::KEY.public_key.to_pem].each do |pem|
      assert_equal WRONG, app("1234", pem).problem, pem
    end
  end

  def test_has_no_problem_with_an_id_and_its_key
    app = self.app

    assert_equal [nil, true], [app.problem, app.given?]
  end

  private

  def app(id = "1234", pem = AppKey::PEM) = Cutter::GitHub::App.new(id, pem, @clock, reader: "the build cop")
end
