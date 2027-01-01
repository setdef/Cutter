# frozen_string_literal: true

require "stringio"
require "time"
require "cutter/github/app"
require "cutter/github/app_token"
require "cutter/github/installation"
require "cutter/step"
require "support/app_key"
require "support/canned_app"
require "support/github_stand_in"

class InstallationTestCase < Minitest::Test
  INSTALLATION = CannedApp::INSTALLATION
  TOKENS = CannedApp::TOKENS

  def initialize(name)
    super
    @stand_in = GitHubStandIn.new
    @log = StringIO.new
  end

  def setup
    @stand_in.start
    CannedApp.answer(@stand_in)
  end

  def teardown = @stand_in.stop

  private

  attr_reader :stand_in, :log

  def requests = @stand_in.requests

  def lines = requests.map(&:line)

  def app_token(pem = AppKey::PEM, out = StringIO.new, clock: Time)
    app = Cutter::GitHub::App.new("1234", pem, Time, reader: "the build cop")
    installation = Cutter::GitHub::Installation.new(app, stand_in.url, "acme/invoice", log)
    Cutter::GitHub::AppToken.new(app, installation, "https://github.com", Cutter::Step.new({}, out), clock:)
  end

  def answer_with(value, expires_at)
    stand_in.on(TOKENS, CannedApp.token(value, expires_at: expires_at.iso8601), 201)
  end

  def mint = installation_token.value

  def installation_token
    app = Cutter::GitHub::App.new("1234", AppKey::PEM, Time, reader: "the build cop")
    Cutter::GitHub::Installation.new(app, @stand_in.url, "acme/invoice", @log).mint
  end
end
