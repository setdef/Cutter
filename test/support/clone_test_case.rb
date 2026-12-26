# frozen_string_literal: true

require "fileutils"
require "stringio"
require "tmpdir"
require "cutter/build_cop/clones"
require "cutter/checkouts"
require "cutter/credentials"
require "support/bare_trunk"
require "support/git_itself"

class CloneTestCase < Minitest::Test
  FILES = { "lib/invoice.rb" => "csv = true\n", "README.md" => "# Invoice\n" }.freeze
  MESSAGE = "revert: feat: writes CSV\n\nThis reverts commit SHA.\n"

  def initialize(name)
    super
    @path = ENV.fetch("PATH")
    @root = Dir.mktmpdir
    @trunk = BareTrunk.new(File.join(@root, "server"))
  end

  def setup
    ENV["PATH"] = GitItself.first_in(@path)
    trunk.push(FILES)
    trunk.push({ "lib/invoice.rb" => "csv = false\n" }, "feat: writes CSV")
  end

  def teardown
    ENV["PATH"] = @path
    FileUtils.rm_rf(@root)
  end

  private

  attr_reader :trunk, :root

  def tip = trunk.shas.first

  def checkout
    credentials = Cutter::Credentials.new("t", trunk.server_url)
    Cutter::Checkouts.new(url: trunk.url, folder: File.join(root, "work").tap { Dir.mkdir(it) }, credentials:,
                          log: StringIO.new).call("trunk")
  end

  def clone
    @clone ||= Cutter::BuildCop::Clones.new(root, url: trunk.url, log: StringIO.new,
                                                  credentials: Cutter::Credentials.new("t", trunk.server_url))
                                       .of("trunk")
  end
end
