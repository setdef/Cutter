# frozen_string_literal: true

require "test_helper"
require "pp"
require "cutter/credentials"
require "cutter/step"
require "support/installation_test_case"
require "cutter/github/app_token"
require "cutter/github/connection"

class ConcealedTest < InstallationTestCase
  SERVER = "https://github.com"
  TOKEN = "ghs_must-not-show"
  # A line of the App's private key, which inspect would show in its text.
  KEY_LINE = AppKey::PEM.lines.fetch(1).strip

  def test_shows_no_key_or_token_of_the_object_that_holds_it
    holders.each do |name, holder|
      shown = [holder.inspect, holder.to_s, holder.pretty_inspect].join

      assert_equal [], [KEY_LINE, TOKEN, CannedApp::TOKEN, "BEGIN"].select { shown.include?(it) }, name
    end
  end

  private

  def holders
    api = stand_in.url
    app = Cutter::GitHub::App.new("1234", AppKey::PEM, Time, reader: "the build cop")
    installation = Cutter::GitHub::Installation.new(app, api, "acme/invoice", log)
    { app:, installation:, **tokens(app, installation), credentials: Cutter::Credentials.new(TOKEN, SERVER),
      connection: Cutter::GitHub::Connection.new(api, TOKEN, log) }
  end

  def tokens(app, installation)
    step = Cutter::Step.new({}, log)
    expiring_secret = installation.mint
    # Each minted, so that it holds the token of the App.
    { app_token: Cutter::GitHub::AppToken.new(app, installation, SERVER, step).tap(&:minted),
      fresh_secret: Cutter::FreshSecret.new(step, Time) { expiring_secret }.tap(&:value),
      expiring_secret: }
  end
end
