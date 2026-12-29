# frozen_string_literal: true

require "test_helper"
require "support/connect_winget_test_case"

class WinGetAccountLoginTest < ConnectWinGetTestCase
  def test_reads_github_through_gh_until_a_person_gives_the_accounts_token
    connect("--dry-run")

    assert_equal [FakeGh::LOGIN], credentials("/repos/")
  end

  def test_checks_the_accounts_token_with_that_token
    connect

    assert_equal [FakeGh::LOGIN, "Bearer a-token"], credentials("/repos/acme/invoice")
  end

  private

  def credentials(path) = GitHubStandIn::Request.credentials(owner.github.requests, path)
end
