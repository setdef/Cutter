# frozen_string_literal: true

require "test_helper"
require "support/release_archives_test_case"

class ReleaseArchivesTest < ReleaseArchivesTestCase
  APPS = %w[cutter-aarch64-linux.tar.gz cutter-arm64-darwin.tar.gz cutter-x64-mingw-ucrt.zip
            cutter-x86_64-linux.tar.gz].freeze

  def test_writes_the_source_and_the_app_of_every_platform
    write(FledgeShell.new)

    assert_equal ["cutter-1.2.0.tar.gz", *APPS], Dir.children(folder).sort
  end

  def test_names_the_source_for_the_commit_when_no_release_publishes_it
    write(FledgeShell.new(shown: "cutter 0123456"), version: "")

    assert_equal ["cutter-0123456.tar.gz", *APPS], Dir.children(folder).sort
  end

  def test_tries_the_app_for_a_mac
    assert_equal "arm64-darwin/cutter-arm64-darwin/cutter", tried("arm64-darwin-27")
  end

  def test_tries_the_app_for_windows
    assert_equal "x64-mingw-ucrt/cutter-x64-mingw-ucrt/cutter.exe", tried("x64-mingw-ucrt")
  end

  private

  def tried(computer)
    shell = FledgeShell.new
    write(shell, computer)
    shell.commands.find { it.last == "--version" }.first.split("/").last(3).join("/")
  end
end
