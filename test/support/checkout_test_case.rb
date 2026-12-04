# frozen_string_literal: true

require "fileutils"
require "stringio"
require "tmpdir"
require "cutter/checkout"
require "cutter/credentials"
require "cutter/git"
require "cutter/reached_branch"
require "cutter/remote"
require "support/bare_trunk"
require "support/git_itself"

class CheckoutTestCase < Minitest::Test
  FILES = { "docs/CHANGELOG.md" => "## [Unreleased]\n", "README.md" => "# Invoice\n" }.freeze

  def initialize(name)
    super
    @path = ENV.fetch("PATH")
    @root = Dir.mktmpdir
    @trunk = BareTrunk.new(File.join(@root, "server"))
    @checkout = checkout_of(@trunk.url)
  end

  def setup
    ENV["PATH"] = GitItself.first_in(@path)
    trunk.push(FILES)
    Dir.mkdir(folder)
    checkout.fetch
  end

  def teardown
    ENV["PATH"] = @path
    FileUtils.rm_rf(@root)
  end

  private

  attr_reader :trunk, :checkout

  def folder = File.join(@root, "checkout")

  def path(name) = File.join(folder, name)

  def checkout_of(url)
    log = StringIO.new
    credentials = Cutter::Credentials.new("t", @trunk.server_url)
    remote = Cutter::Remote.new(url:, reach: Cutter::ReachedBranch.new("trunk"), credentials:, log:)
    Cutter::Checkout.new(Cutter::Git.new(folder, log), folder, remote)
  end

  def commit_change
    checkout.write("README.md", "# Changed\n")
    checkout.stage
    checkout.commit("chore: record v0.4.0 in the changelog")
  end
end
