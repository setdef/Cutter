# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"
require "cutter/git"

class GitBytesTest < Minitest::Test
  # A line that isn't UTF-8 and ends as Windows ends one.
  LINE = [0xE9, 0x0D, 0x0A].pack("C*")

  def test_passes_bytes_to_git_and_back_as_they_are
    Dir.mktmpdir do |folder|
      git = Cutter::Git.new(folder, StringIO.new).tap { it.run(%w[init -q]) }
      blob = git.bytes(%w[hash-object -w --stdin], LINE).strip

      assert_equal LINE, git.bytes(["cat-file", "blob", blob])
    end
  end

  def test_raises_a_failure_that_names_the_command
    git = Cutter::Git.new(Dir.pwd, StringIO.new)

    assert_equal "git cat-file failed", assert_raises(Cutter::GitFailure) { git.bytes(%w[cat-file blob none]) }.message
  end
end
