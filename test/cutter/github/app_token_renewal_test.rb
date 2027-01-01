# frozen_string_literal: true

require "test_helper"
require "support/installation_test_case"

class GitHubAppTokenRenewalTest < InstallationTestCase
  Clock = Struct.new(:now)
  NOW = Time.utc(2027, 1, 1, 12)
  STORED = ->(config) { File.read(config.last[/--file=(.*)\z/, 1].delete("\\")) }

  def test_gives_git_the_newer_token_once_the_time_of_the_first_is_nearly_up
    clock = Clock.new(NOW)
    token = holding("ghs_first", clock)
    answer_with("ghs_second", NOW + 7200)
    clock.now = NOW + 3300

    assert_includes token.with(&STORED), ":ghs_second@"
  end

  def test_masks_each_new_token
    out = StringIO.new
    token = app_token(AppKey::PEM, out)
    %w[ghs_first ghs_second].each { mint_expired(token, it) }

    assert_equal "::add-mask::ghs_first\n::add-mask::ghs_second\n", out.string
  end

  private

  def holding(value, clock)
    answer_with(value, NOW + 3600)
    app_token(clock:).tap(&:minted)
  end

  def mint_expired(token, value)
    answer_with(value, Time.utc(2000))
    token.minted
  end
end
