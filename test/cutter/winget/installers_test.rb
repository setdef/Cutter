# frozen_string_literal: true

require "test_helper"
require "cutter/winget/installers"
require "support/winget_files"

class WinGetInstallersTest < Minitest::Test
  FIND = ->(assets) { Cutter::WinGet::Installers.new(assets).to_h }
  ADDRESS = "https://github.com/acme/invoice/releases/download/v0.4.0"
  ZIPS = %w[invoice-x64-mingw-ucrt.zip invoice-aarch64-mingw-ucrt.zip invoice-x86_64-linux.tar.gz].freeze
  ARCHIVE = lambda do |architecture, processor|
    folder = "invoice-#{processor}-mingw-ucrt"
    { "Architecture" => architecture, "InstallerUrl" => "#{ADDRESS}/#{folder}.zip", "InstallerSha256" => "AB" * 32,
      "NestedInstallerFiles" => [{ "RelativeFilePath" => "#{folder}\\invoice.exe",
                                   "PortableCommandAlias" => "invoice" }] }
  end

  def test_lists_the_archive_of_each_processor
    assert_equal({ "InstallerType" => "zip", "NestedInstallerType" => "portable",
                   "Installers" => [ARCHIVE.call("x64", "x64"), ARCHIVE.call("arm64", "aarch64")] },
                 FIND.call(WinGetFiles.assets(*ZIPS)))
  end

  def test_lists_a_setup_program_before_an_archive
    setup = "invoice-x64-mingw-ucrt-setup.exe"

    assert_equal({ "InstallerType" => "nullsoft", "Scope" => "user",
                   "Installers" => [{ "Architecture" => "x64", "InstallerUrl" => "#{ADDRESS}/#{setup}",
                                      "InstallerSha256" => "AB" * 32 }] }, FIND.call(WinGetFiles.assets(*ZIPS, setup)))
  end

  def test_refuses_a_release_with_no_app_for_windows
    assert_equal "the release has no app for Windows, by the names that Fledge gives its files",
                 refusal(WinGetFiles.assets("invoice-0.4.0.gem"))
  end

  def test_refuses_a_release_with_two_apps
    assert_equal "the release has more than one app for Windows: invoice, receipt",
                 refusal(WinGetFiles.assets(*ZIPS, "receipt-x64-mingw-ucrt.zip"))
  end

  def test_refuses_a_file_that_github_gives_no_digest_for
    assert_equal "GitHub gives no SHA-256 for #{ZIPS.first} of v0.4.0",
                 refusal(WinGetFiles.assets(*ZIPS, digest: nil))
  end

  private

  def refusal(assets) = assert_raises(Cutter::WinGet::Unready) { FIND.call(assets) }.message
end
