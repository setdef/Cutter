# frozen_string_literal: true

require "support/connect_run"
require "support/connected_site"
require "support/keyboard"

class RubyGemsConnectTestCase < Minitest::Test
  def initialize(name)
    super
    @site = ConnectedSite.new
  end

  def setup
    @site.start
    @site.fill
  end

  def teardown = @site.stop

  private

  attr_reader :site

  def connect(*words, input: Keyboard.typing("ada", "pass word")) = ConnectRun.of(@site.url, input, words)

  def assert_stopped(message, run) = assert_equal([2, "cutter: #{message}", nil], run.stop)
end
