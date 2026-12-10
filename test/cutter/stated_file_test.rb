# frozen_string_literal: true

require "test_helper"
require "cutter/stated_file"
require "cutter/version"
require "cutter/version_file"

class StatedFileTest < Minitest::Test
  # A file whose one line is the version.
  PLAIN = Cutter::VersionFile.list([{ "path" => "VERSION", "before" => "", "after" => "" }]).fetch(0)

  def test_compares_a_version_of_three_numbers
    assert Cutter::StatedFile.new(PLAIN, "0.10.3\n").ahead_of?(Cutter::Version.parse("0.4.0"))
  end

  def test_compares_no_version_that_is_not_three_numbers
    unreadable = ["1.0", "1.0.0.1", "1.0.0-rc.1", "1.0.0+build.5", "1.0.0.pre"]

    assert_equal([true] * unreadable.size, unreadable.map { Cutter::StatedFile.new(PLAIN, "#{it}\n").unreadable? })
  end

  # A file that states its text as it is, so that a test can hand `StatedFile`
  # text that no real kind of file would state: a prefix, nothing, a line end.
  # It reads a version in `spelling`, as a line of a version file does.
  Verbatim = Struct.new(:path, :spelling) do
    def stated(text) = text

    def reading(text) = spelling.read(text)
  end

  def test_compares_no_stated_text_that_only_resembles_three_numbers
    file = Verbatim.new("VERSION", Cutter::VersionSpelling::SEMVER)
    unreadable = ["v1.0.0", "", "1.0.0\n"]

    assert_equal([true] * unreadable.size, unreadable.map { Cutter::StatedFile.new(file, it).unreadable? })
  end
end
