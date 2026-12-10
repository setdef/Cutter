# frozen_string_literal: true

require "stringio"
require "cutter/github/app"
require "cutter/github/app_token"
require "cutter/github/build_cop_client"
require "cutter/github/installation"
require "cutter/github/client"
require "cutter/github/watch_client"
require "cutter/page"
require "cutter/step"
require "support/app_key"
require "support/artifact_folder"
require "support/canned_release"
require "support/github_stand_in"

class ClientTestCase < Minitest::Test
  REPO = CannedRelease::REPO
  # A SHA256SUMS that holds each stored name, one to a line.
  SUMS = ->(names) { { "SHA256SUMS" => "#{names.keys.join("\n")}\n" } }

  def initialize(name)
    super
    @stand_in = GitHubStandIn.new
    @canned = CannedRelease.new(@stand_in)
    @log = StringIO.new
    @connection = Cutter::GitHub::Connection.new(@stand_in.url, "secret-token", @log)
  end

  def setup = @stand_in.start

  def teardown = @stand_in.stop

  private

  attr_reader :stand_in, :canned, :log, :connection

  def client = Cutter::GitHub::Client.new(@connection, "acme/invoice", "7")

  def cop = Cutter::GitHub::BuildCopClient.new(@connection, "acme/invoice", app_token("", ""))

  def app_cop(id = "1234", pem = AppKey::PEM)
    Cutter::GitHub::BuildCopClient.new(@connection, "acme/invoice", app_token(id, pem))
  end

  def app_token(id, pem, reader: "the build cop")
    app = Cutter::GitHub::App.new(id, pem, Time, reader:)
    installation = Cutter::GitHub::Installation.new(app, @stand_in.url, "acme/invoice", @log)
    Cutter::GitHub::AppToken.new(app, installation, "https://github.com", Cutter::Step.new({}, StringIO.new))
  end

  def watch = Cutter::GitHub::WatchClient.new(@connection, "acme/invoice")

  def publish(name, content, stored: {}, prerelease: false)
    @canned.publishing(name, "SHA256SUMS", stored:)
    yield if block_given?
    ArtifactFolder.open("file" => content) do |folder|
      assets = { name => File.join(folder, "file") }
      client.publish_release(tag: "v0.4.0", page: Cutter::Page.new("Invoice 0.4.0", "### Added\n\n- Reads CSV.\n"),
                             assets:, prerelease:, &SUMS)
    end
  end

  def publish_no_files
    @canned.publishing
    client.publish_release(tag: "v0.4.0", page: Cutter::Page.new("Invoice 0.4.0", "### Added\n\n- Reads CSV.\n"),
                           assets: {}) { {} }
  end

  def request(index) = @stand_in.requests.fetch(index)
end
