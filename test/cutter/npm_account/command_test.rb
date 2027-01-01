# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "cutter/npm_account/command"

class NpmAccountCommandTest < Minitest::Test
  SIZES = { 0 => "0 kB", 1 => "1 kB", 20_001 => "21 kB", 999_000 => "999 kB", 1_000_000 => "1.0 MB",
            3_260_000 => "3.3 MB" }.freeze
  WAIT = "NPM_CONFIG_FETCH_TIMEOUT"
  # A package of 3 MB is 4 MB once npm has encoded it, which take 200 seconds.
  WAITS = { 0 => "60000", 1 => "60001", 3_000_000 => "260000" }.freeze

  def test_shows_a_files_name_and_size_and_not_its_folder
    SIZES.each do |bytes, size|
      assert_equal "publish invoice-0.4.0.tgz (#{size}) --tag latest", publishing(bytes, &:to_s)
    end
  end

  def test_shows_every_other_word_as_it_is
    assert_equal "trust list @acme/invoice", Cutter::NpmAccount::Command.new(%w[trust list @acme/invoice]).to_s
  end

  def test_gives_npm_a_minute_and_the_time_to_send_the_package_at_20_kb_a_second
    WAITS.each { |bytes, wait| assert_equal wait, publishing(bytes, &:limit).fetch(WAIT) }
  end

  def test_gives_npm_a_minute_for_every_other_request
    assert_equal "60000", Cutter::NpmAccount::Command.new(%w[trust list invoice]).limit.fetch(WAIT)
  end

  private

  def publishing(bytes)
    Dir.mktmpdir do |folder|
      path = File.join(folder, "invoice-0.4.0.tgz")
      File.open(path, "wb") { it.truncate(bytes) }
      yield Cutter::NpmAccount::Command.new(["publish", path, "--tag", "latest"])
    end
  end
end
