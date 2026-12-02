# frozen_string_literal: true

require "test_helper"
require "cutter/github/app_credentials"
require "support/installation_test_case"

class GitHubAppCredentialsTest < InstallationTestCase
  def test_gives_git_the_apps_token_minted_once_for_every_push
    credentials = app_credentials
    stores = Array.new(2) { credentials.with { File.read(it.last[/--file=(.*)\z/, 1].delete("\\")) } }

    assert_equal [["https://x-access-token:#{CannedApp::TOKEN}@github.com\n"] * 2, [INSTALLATION, TOKENS]],
                 [stores, lines]
  end

  def test_mints_nothing_until_git_needs_it
    app_credentials

    assert_empty requests
  end

  private

  def app_credentials
    app = Cutter::GitHub::App.new("1234", AppKey::PEM, Time)
    installation = Cutter::GitHub::Installation.new(app, stand_in.url, "acme/invoice", log)
    Cutter::GitHub::AppCredentials.new(installation, "https://github.com")
  end
end
