# frozen_string_literal: true

require "test_helper"
require "time"
require "support/installation_test_case"

class GitHubAppTokenExpiryTest < InstallationTestCase
  Clock = Struct.new(:now)
  NOW = Time.utc(2027, 1, 1, 12)

  def test_mints_another_token_once_the_first_has_expired
    stand_in.on(TOKENS, { token: CannedApp::TOKEN, expires_at: (Time.now - 60).utc.iso8601 }, 201)
    token = app_token
    2.times { token.minted }

    assert_equal 2, lines.count(TOKENS)
  end

  def test_mints_another_token_five_minutes_before_the_first_expires
    assert_equal 2, mints_of_a_token_that_expires(NOW + 300)
  end

  def test_keeps_a_token_that_expires_in_more_than_five_minutes
    assert_equal 1, mints_of_a_token_that_expires(NOW + 301)
  end

  private

  def mints_of_a_token_that_expires(time)
    answer_with(CannedApp::TOKEN, time)
    token = app_token(clock: Clock.new(NOW))
    2.times { token.minted }
    lines.count(TOKENS)
  end
end
