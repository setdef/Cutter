# frozen_string_literal: true

require "stringio"
require "cutter/github/app"
require "cutter/github/installation"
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

  def mint
    app = Cutter::GitHub::App.new("1234", AppKey::PEM, Time)
    Cutter::GitHub::Installation.new(app, @stand_in.url, "acme/invoice", @log).mint
  end
end
