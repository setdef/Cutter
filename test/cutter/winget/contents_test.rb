# frozen_string_literal: true

require "test_helper"
require "support/winget_files"

class WinGetContentsTest < Minitest::Test
  LOOK = lambda do |bytes, read: bytes|
    file = WinGetFiles.whole(["Invoice-win-x64.zip"], bytes).files.first
    WinGetFiles.contents(read).program(file)
  end

  def test_takes_the_program_that_the_archive_is_named_for
    assert_equal "app/invoice.exe", LOOK.call("app/ruby.exe\napp/invoice.exe\napp/README.md\n")
  end

  def test_takes_the_only_program
    assert_equal "inv.exe", LOOK.call("inv.exe\nREADME.md\n")
  end

  def test_refuses_an_archive_whose_program_it_cant_tell
    { "a.exe\nb.exe\n" => "a.exe, b.exe", "README.md\n" => "it has none" }.each do |bytes, found|
      assert_equal "Cutter can't tell which program in Invoice-win-x64.zip is the app: #{found}", refusal(bytes)
    end
  end

  def test_refuses_a_file_that_is_no_archive
    assert_equal "Invoice-win-x64.zip is no archive that opens", refusal("")
  end

  def test_refuses_bytes_that_differ_from_githubs_digest
    assert_equal "Invoice-win-x64.zip differs from GitHub's digest of it", refusal("inv.exe\n", read: "other.exe\n")
  end

  private

  def refusal(...) = assert_raises(Cutter::WinGet::Unready) { LOOK.call(...) }.message
end
