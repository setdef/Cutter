# frozen_string_literal: true

require "test_helper"
require "cutter/stated_files"
require "cutter/version"
require "cutter/version_file"
require "support/fake_github"

class StatedFilesTest < Minitest::Test
  COMMIT = "4f2a9c1#{'0' * 33}".freeze
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  PLAIN = { "path" => "VERSION", "before" => "", "after" => "" }.freeze
  MISSING = { "path" => "lib/invoice/missing.rb", "kind" => "version.rb" }.freeze
  PREVIEW = Cutter::Version.parse("0.4.0")

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  def test_finds_each_file_that_states_a_higher_version_by_its_numbers
    files = stated([GEM, PLAIN], %(VERSION = "0.10.0"\n), "0.4.0\n")

    assert_equal ["lib/invoice/version.rb states 0.10.0"], files.ahead_of(PREVIEW).map(&:to_s)
  end

  def test_finds_a_file_that_states_nothing_it_can_compare_ahead_of_nothing
    files = stated([GEM, PLAIN, MISSING], "module Invoice\nend\n", "1.0.0-rc.1\n")

    assert_equal [], files.ahead_of(PREVIEW)
  end

  def test_gives_the_version_a_file_states_that_it_cannot_read
    files = stated([GEM, PLAIN], %(VERSION = "0.3.2"\n), "1.0.0-rc.1\n")

    assert_equal "1.0.0-rc.1", files.unread
  end

  def test_gives_each_version_it_cannot_read
    files = stated([GEM, PLAIN], %(VERSION = "1.02.0"\n), "1.0.0-rc.1\n")

    assert_equal "1.02.0 or 1.0.0-rc.1", files.unread
  end

  def test_gives_a_version_two_files_state_once
    files = stated([GEM, PLAIN], %(VERSION = "1.02.0"\n), "1.02.0\n")

    assert_equal "1.02.0", files.unread
  end

  def test_gives_no_unread_version_for_a_file_that_states_none_or_is_no_file
    files = stated([GEM, PLAIN, MISSING], "module Invoice\nend\n", nil)

    assert_nil files.unread
  end

  private

  def stated(declared, gem, plain)
    @github = FakeGitHub.new(files: { ["lib/invoice/version.rb", COMMIT] => gem, ["VERSION", COMMIT] => plain })
    Cutter::StatedFiles.read(@github, Cutter::VersionFile.list(declared), COMMIT)
  end
end
