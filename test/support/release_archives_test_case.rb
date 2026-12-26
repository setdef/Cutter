# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "support/fledge_shell"
require_relative "../../tasks/commit_build"
require_relative "../../tasks/release_archives"

class ReleaseArchivesTestCase < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def initialize(name)
    super
    # Each test writes the archives into a scratch folder of its own.
    @scratch = Dir.mktmpdir
    @folder = File.join(@scratch, "archives")
  end

  def teardown = FileUtils.remove_entry(@scratch)

  private

  # @dynamic folder
  attr_reader :folder

  def write(shell, computer = "x86_64-linux", version: "1.2.0")
    ReleaseArchives.new(CommitBuild.new(ROOT, version, shell), shell, @folder).write(computer)
  end
end
