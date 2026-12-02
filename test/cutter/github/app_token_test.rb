# frozen_string_literal: true

require "test_helper"
require "support/installation_test_case"

class GitHubAppTokenTest < InstallationTestCase
  def test_gives_git_the_apps_token_minted_once_for_every_push_and_request
    token = app_token
    stores = Array.new(2) { token.with { File.read(it.last[/--file=(.*)\z/, 1].delete("\\")) } }

    assert_equal [["https://x-access-token:#{CannedApp::TOKEN}@github.com\n"] * 2, CannedApp::TOKEN,
                  [INSTALLATION, TOKENS]],
                 [stores, token.minted, lines]
  end

  def test_mints_nothing_until_it_is_needed
    token = app_token

    assert_equal [true, nil, []], [token.given?, token.problem, requests]
  end

  def test_gives_the_apps_problem
    assert_equal "the app-id input is set, but the build cop got no app-private-key secret", app_token("").problem
  end
end
