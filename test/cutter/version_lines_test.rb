# frozen_string_literal: true

require "test_helper"
require "cutter/version_file"
require "cutter/version_lines"
require "cutter/written_line"
require "support/canned_files"
require "support/fake_github"

class VersionLinesTest < Minitest::Test
  PARENT = "3e1d2c4#{'0' * 33}".freeze
  GEM = "lib/invoice/version.rb"
  FILE = Cutter::VersionFile.declared("path" => GEM, "kind" => "version.rb").first

  def test_names_the_files_contents_with_the_line_written
    lines = held(GEM => ruby("0.3.2"))

    assert_equal CannedFiles.blob(ruby("0.4.0")), lines.sha(GEM)
  end

  def test_keeps_each_byte_of_a_file_in_another_encoding
    latin = "# écrit\n#{ruby('0.3.2')}".encode("ISO-8859-1").b

    assert_equal latin.sub("0.3.2", "0.4.0"), held(GEM => latin).contents(GEM)
  end

  def test_names_nothing_for_a_line_it_wouldnt_write
    assert_nil held(GEM => ruby("0.5.0")).sha(GEM)
  end

  def test_names_nothing_for_a_file_gone_at_the_parent
    assert_nil held({}).sha(GEM)
  end

  def test_reads_nothing_for_a_path_that_is_no_version_files
    github = FakeGitHub.new
    Cutter::VersionLines.new(github, PARENT, [Cutter::WrittenLine.new(FILE, "0.4.0")]).sha("README.md")

    assert_empty github.requests
  end

  def test_names_contents_as_git_does
    assert_equal "e69de29bb2d1d6434b8b29ae775ad8c2e48c5391", Cutter::VersionLines.blob("")
  end

  private

  def held(files)
    github = FakeGitHub.new(files: files.transform_keys { [it, PARENT] })
    Cutter::VersionLines.new(github, PARENT, [Cutter::WrittenLine.new(FILE, "0.4.0")])
  end

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)
end
