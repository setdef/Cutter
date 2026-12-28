# frozen_string_literal: true

require "cutter/recipes/app_key"
require "support/installation_test_case"

class AppKeyTestCase < InstallationTestCase
  # A GitHub App that is installed on the tap.
  TAP = "acme/homebrew-tap"

  def initialize(name)
    super
    @out = StringIO.new
  end

  def setup
    super
    stand_in.on("GET /repos/#{TAP}/installation", { "id" => 42 })
    stand_in.on("POST /app/installations/42/access_tokens", { "token" => CannedApp::TOKEN }, 201)
  end

  private

  # What the job writes on standard output.
  attr_reader :out

  def key(id: "1234", pem: AppKey::PEM)
    env = { "CUTTER_APP_ID" => id, "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => "https://github.com" }
    Cutter::Recipes::AppKey.new(env, pem, "homebrew", [Cutter::Step.new({}, out), log]).of(TAP)
  end
end
