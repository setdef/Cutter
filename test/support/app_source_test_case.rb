# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "support/child_ruby"
require_relative "../../tasks/app_source"

class AppSourceTestCase < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  COMMIT = "0123456789abcdef0123456789abcdef01234567"

  def initialize(name)
    super
    # Each test writes the app's folder into a scratch folder of its own.
    @scratch = Dir.mktmpdir
    @folder = File.join(@scratch, "cutter")
  end

  def teardown = FileUtils.remove_entry(@scratch)

  private

  def write(version, root = ROOT) = AppSource.new(root, version, COMMIT).write(@folder)

  def cutter(*words) = ChildRuby.capture({}, File.join(@folder, "exe/cutter"), *words, stdin_data: "")

  def settings = File.binread(File.join(@folder, "fledge.kdl"))

  def entries = Dir.children(@folder).sort
end
