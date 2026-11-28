# frozen_string_literal: true

require "fileutils"
require "stringio"
require "tmpdir"
require "cutter/checkout"
require "cutter/credentials"
require "cutter/git"
require "cutter/remote"
require "support/bare_trunk"

# The tests of Cutter::Checkout. Each test gets a checkout, fetched, of a
# BareTrunk that holds FILES, in a temporary folder of its own.
class CheckoutTestCase < Minitest::Test
  FILES = { "docs/CHANGELOG.md" => "## [Unreleased]\n", "README.md" => "# Invoice\n" }.freeze

  def initialize(name)
    super
    @root = Dir.mktmpdir
    @trunk = BareTrunk.new(File.join(@root, "server"))
    @checkout = checkout_of(@trunk.url)
  end

  def setup
    trunk.push(FILES)
    Dir.mkdir(folder)
    checkout.fetch
  end

  def teardown = FileUtils.rm_rf(@root)

  private

  attr_reader :trunk, :checkout

  def folder = File.join(@root, "checkout")

  def path(name) = File.join(folder, name)

  def checkout_of(url)
    remote = Cutter::Remote.new(url:, branch: "trunk", credentials: Cutter::Credentials.new("t", @trunk.server_url))
    Cutter::Checkout.new(Cutter::Git.new(folder, StringIO.new), folder, remote)
  end

  # Commits a change to README.md, as the record commit would.
  def commit_change
    checkout.write("README.md", "# Changed\n")
    checkout.stage
    checkout.commit("chore: record v0.4.0 in the changelog")
  end
end
