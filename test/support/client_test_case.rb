# frozen_string_literal: true

require "stringio"
require "cutter/github/client"
require "cutter/page"
require "support/artifact_folder"
require "support/canned_release"
require "support/github_stand_in"

# The tests of Cutter::GitHub::Client. Each test gets a client for
# acme/invoice's run 7 with the token `secret-token`, talking to a
# GitHubStandIn of its own, and the log the client writes.
class ClientTestCase < Minitest::Test
  REPO = CannedRelease::REPO
  # A SHA256SUMS that holds each stored name, one to a line.
  SUMS = ->(names) { { "SHA256SUMS" => "#{names.keys.join("\n")}\n" } }

  def initialize(name)
    super
    @stand_in = GitHubStandIn.new
    @canned = CannedRelease.new(@stand_in)
    @log = StringIO.new
    @client = Cutter::GitHub::Client.new(Cutter::GitHub::Connection.new(@stand_in.url, "secret-token", @log),
                                         "acme/invoice", "7")
  end

  def setup = @stand_in.start

  def teardown = @stand_in.stop

  private

  attr_reader :stand_in, :canned, :log, :client

  # Publishes v0.4.0 with one file, named `name`, that holds `content`, and
  # a SHA256SUMS that holds the names GitHub stored, one to a line. GitHub
  # stores each file under the name `stored` maps it to, if it does.
  # Yields, once GitHub is set to answer, for a test to change an answer.
  def publish(name, content, stored: {})
    @canned.publishing(name, "SHA256SUMS", stored:)
    yield if block_given?
    ArtifactFolder.open("file" => content) do |folder|
      assets = { name => File.join(folder, "file") }
      @client.publish_release(tag: "v0.4.0", page: Cutter::Page.new("Invoice 0.4.0", "### Added\n\n- Reads CSV.\n"),
                              assets:, &SUMS)
    end
  end

  def request(index) = @stand_in.requests.fetch(index)
end
