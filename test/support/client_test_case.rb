# frozen_string_literal: true

require "stringio"
require "cutter/github/client"
require "support/artifact_folder"
require "support/canned_release"
require "support/github_stand_in"

# The tests of Cutter::GitHub::Client. Each test gets a client for
# acme/invoice's run 7 with the token `secret-token`, talking to a
# GitHubStandIn of its own, and the log the client writes.
class ClientTestCase < Minitest::Test
  REPO = CannedRelease::REPO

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

  # Publishes v0.4.0 with one file, named `name`, that holds `content`.
  def publish(name, content)
    @canned.publishing(name)
    ArtifactFolder.open("file" => content) do |folder|
      @client.publish_release(tag: "v0.4.0", title: "Invoice 0.4.0", assets: { name => File.join(folder, "file") })
    end
  end

  def request(index) = @stand_in.requests.fetch(index)
end
