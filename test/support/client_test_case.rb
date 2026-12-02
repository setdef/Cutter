# frozen_string_literal: true

require "stringio"
require "cutter/github/build_cop_client"
require "cutter/github/client"
require "cutter/github/watch_client"
require "cutter/page"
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

  def cop = Cutter::GitHub::BuildCopClient.new(@connection, "acme/invoice")

  def watch = Cutter::GitHub::WatchClient.new(@connection, "acme/invoice")

  def publish(name, content, stored: {})
    @canned.publishing(name, "SHA256SUMS", stored:)
    yield if block_given?
    ArtifactFolder.open("file" => content) do |folder|
      assets = { name => File.join(folder, "file") }
      client.publish_release(tag: "v0.4.0", page: Cutter::Page.new("Invoice 0.4.0", "### Added\n\n- Reads CSV.\n"),
                             assets:, &SUMS)
    end
  end

  def request(index) = @stand_in.requests.fetch(index)
end
