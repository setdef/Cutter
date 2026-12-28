# frozen_string_literal: true

require "test_helper"
require "cutter/recipes/app_key"
require "support/installation_test_case"

class RecipesAppKeyTest < InstallationTestCase
  TAP = "acme/homebrew-tap"
  MISSING = "the job got no GitHub App; give it app-id, app-environment, and the app-private-key secret"
  UNINSTALLED = "your GitHub App can't push to #{TAP}; install it there, with Contents read and write".freeze

  def initialize(name)
    super
    @out = StringIO.new
  end

  def setup
    super
    stand_in.on("GET /repos/#{TAP}/installation", { "id" => 42 })
    stand_in.on("POST /app/installations/42/access_tokens", { "token" => CannedApp::TOKEN }, 201)
  end

  def test_asks_for_a_token_that_can_write_to_the_tap_alone_and_change_no_workflow
    key.with { nil }

    assert_equal({ "repositories" => ["homebrew-tap"], "permissions" => { "contents" => "write" } },
                 requests.last.json)
  end

  def test_gives_git_the_token_in_a_file_and_hides_it_in_the_log
    settings = key.with(&:itself)

    refute_includes settings.join, CannedApp::TOKEN
    assert_equal "::add-mask::#{CannedApp::TOKEN}\n", @out.string
  end

  def test_says_that_the_job_got_no_app = assert_equal(MISSING, refusal(id: "", pem: ""))

  def test_says_what_is_wrong_with_half_of_an_app
    assert_equal "the app-id input is set, but the homebrew job got no app-private-key secret", refusal(pem: "")
  end

  def test_says_where_to_install_an_app_that_github_knows_nothing_of_there
    stand_in.on("GET /repos/#{TAP}/installation", {}, 404)

    assert_equal UNINSTALLED, refusal
  end

  def test_leaves_a_failure_of_githubs_as_it_is
    stand_in.on("GET /repos/#{TAP}/installation", {}, 502)

    assert_raises(Cutter::GitHub::Error) { key.with { flunk } }
  end

  def test_shows_no_key_when_something_prints_it = refute_includes(key.inspect, "PRIVATE")

  private

  def key(id: "1234", pem: AppKey::PEM)
    env = { "CUTTER_APP_ID" => id, "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => "https://github.com" }
    Cutter::Recipes::AppKey.new(env, pem, "homebrew", [Cutter::Step.new({}, @out), log]).of(TAP)
  end

  def refusal(**) = assert_raises(Cutter::Unpublishable) { key(**).with { flunk } }.message
end
