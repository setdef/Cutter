# frozen_string_literal: true

require "test_helper"
require "support/installation_test_case"

class GitHubInstallationTest < InstallationTestCase
  def test_mints_a_token_of_the_installation_on_the_repository
    assert_equal [CannedApp::TOKEN, [INSTALLATION, TOKENS]], [mint, lines]
  end

  def test_gives_a_token_that_lasts_until_the_time_github_says
    token = installation_token

    assert_equal([true, false], [Time.utc(2998), Time.utc(2999)].map { token.outlasts?(it) })
  end

  def test_asks_for_contents_and_workflows_write_on_the_repository_alone
    mint

    assert_equal({ "repositories" => ["invoice"], "permissions" => { "contents" => "write", "workflows" => "write" } },
                 requests.last.json)
  end

  def test_asks_with_a_json_web_token_the_apps_key_signed
    mint

    assert(requests.all? { AppKey.decoded(it.headers["authorization"].delete_prefix("Bearer ")).last })
  end
end
