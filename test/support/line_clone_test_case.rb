# frozen_string_literal: true

require "fileutils"
require "stringio"
require "tmpdir"
require "cutter/credentials"
require "cutter/line_clones"
require "cutter/release_line"
require "support/bare_trunk"
require "support/git_itself"
require "support/line_server"

class LineCloneTestCase < Minitest::Test
  SUMS = "### Added\n\n- `invoice total` sums the lines.\n"
  RELEASED = "## [1.0.0] - 2026-11-02\n\n#{SUMS}".freeze
  EXPORTS = "### Added\n\n- `invoice export` writes CSV.\n"
  ROUNDS = "### Fixed\n\n- `invoice total` rounds half to even.\n"

  def initialize(name)
    super
    @path = ENV.fetch("PATH")
    @root = Dir.mktmpdir
    @trunk = BareTrunk.new(File.join(@root, "server"))
    @head = "# Changelog\n\n## [Unreleased]\n\n"
  end

  def setup
    ENV["PATH"] = GitItself.first_in(@path)
    trunk.push({ "CHANGELOG.md" => changelog(SUMS), "lib/total.rb" => "round = :up\n" }, "feat: sum the lines")
    server.tag("v1.0.0", tip)
    server.cut("release/1.0", tip)
    trunk.push({ "CHANGELOG.md" => changelog("", RELEASED) }, "chore: record v1.0.0 in the changelog")
  end

  def teardown
    ENV["PATH"] = @path
    FileUtils.rm_rf(@root)
  end

  private

  attr_reader :trunk

  def server = LineServer.new(trunk)

  def tip = trunk.shas.first

  def changelog(*sections) = "#{@head}#{sections.join("\n")}"

  def release(version)
    server.tag("v#{version}", tip)
    "refs/tags/v#{version}"
  end

  def clones
    Cutter::LineClones.new(@root, url: trunk.url, log: StringIO.new,
                                  credentials: Cutter::Credentials.new("t", trunk.server_url))
  end

  def clone = clones.of(Cutter::ReleaseLine.new("release/1.0", tip, Cutter::Version::STABLE, []), "CHANGELOG.md")
end
