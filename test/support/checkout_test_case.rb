# frozen_string_literal: true

require "fileutils"
require "open3"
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
    @path = ENV.fetch("PATH")
    @root = Dir.mktmpdir
    @trunk = BareTrunk.new(File.join(@root, "server"))
    @checkout = checkout_of(@trunk.url)
  end

  def setup
    use_git_itself
    trunk.push(FILES)
    Dir.mkdir(folder)
    checkout.fetch
  end

  def teardown
    ENV["PATH"] = @path
    FileUtils.rm_rf(@root)
  end

  private

  # Puts git's own program first on PATH. A script named git that an earlier
  # folder of PATH holds may set the author and committer itself, which would
  # make a commit's identity the script's and not the one Cutter sets.
  def use_git_itself
    exec_path = Open3.capture2("git", "--exec-path").first.strip
    ENV["PATH"] = [exec_path, @path].join(File::PATH_SEPARATOR)
  end

  attr_reader :trunk, :checkout

  def folder = File.join(@root, "checkout")

  def path(name) = File.join(folder, name)

  def checkout_of(url)
    log = StringIO.new
    credentials = Cutter::Credentials.new("t", @trunk.server_url)
    remote = Cutter::Remote.new(url:, branch: "trunk", credentials:, log:)
    Cutter::Checkout.new(Cutter::Git.new(folder, log), folder, remote)
  end

  # Commits a change to README.md, as the record commit would.
  def commit_change
    checkout.write("README.md", "# Changed\n")
    checkout.stage
    checkout.commit("chore: record v0.4.0 in the changelog")
  end
end
