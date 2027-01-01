# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "cutter/npm_account/command"

class NpmAccountCommandTest < Minitest::Test
  SIZES = { 0 => "0 kB", 1 => "1 kB", 20_001 => "21 kB", 999_000 => "999 kB", 1_000_000 => "1.0 MB",
            3_260_000 => "3.3 MB" }.freeze

  def test_shows_a_files_name_and_size_and_not_its_folder
    SIZES.each do |bytes, size|
      assert_equal "publish invoice-0.4.0.tgz (#{size}) --tag latest", publishing(bytes, &:to_s)
    end
  end

  def test_shows_every_other_word_as_it_is
    assert_equal "trust list @acme/invoice", Cutter::NpmAccount::Command.new(%w[trust list @acme/invoice]).to_s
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
