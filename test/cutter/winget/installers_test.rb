# frozen_string_literal: true

require "test_helper"
require "cutter/winget/installers"
require "support/winget_files"

class WinGetInstallersTest < Minitest::Test
  FIND = lambda do |*names, bytes: WinGetFiles::BYTES|
    Cutter::WinGet::Installers.new(WinGetFiles.whole(names, bytes), WinGetFiles.contents(bytes)).to_a
  end
  ZIPS = %w[invoice-x64-mingw-ucrt.zip invoice-aarch64-mingw-ucrt.zip].freeze

  def test_says_how_to_install_an_archive
    name = ZIPS.first

    assert_equal [{ "Architecture" => "x64",
                    "InstallerUrl" => "https://github.com/acme/invoice/releases/download/v0.4.0/#{name}",
                    "InstallerSha256" => Digest::SHA256.hexdigest(WinGetFiles::BYTES).upcase,
                    "InstallerType" => "zip", "NestedInstallerType" => "portable",
                    "NestedInstallerFiles" => [{ "RelativeFilePath" => "invoice\\invoice.exe",
                                                 "PortableCommandAlias" => "invoice" }] }], FIND.call(name)
  end

  def test_finds_the_file_of_each_processor_among_a_releases
    { [*ZIPS, "invoice-x86_64-linux.zip", "invoice-0.4.0.gem"] => %w[x64 arm64],
      %w[invoice_0.4.0_windows_amd64.zip invoice_0.4.0_darwin_amd64.zip] => %w[x64],
      %w[invoice-Win64.zip invoice-arm64-pc-windows-msvc.zip] => %w[x64 arm64] }.each do |names, processors|
      assert_equal(processors, FIND.call(*names).map { it.fetch("Architecture") })
    end
  end

  def test_takes_a_setup_program_before_an_archive
    { "nullsoft" => "NullsoftInst", "inno" => "Inno Setup Setup Data" }.each do |kind, bytes|
      found = FIND.call(*ZIPS, "Invoice-x64-setup.exe", bytes:)

      assert_equal([["x64", kind]], found.map { it.values_at("Architecture", "InstallerType") })
    end
  end

  def test_takes_a_setup_program_whose_name_joins_the_word_to_another
    found = FIND.call(*ZIPS, "InvoiceSetup-x64.exe", bytes: "NullsoftInst")

    assert_equal(%w[nullsoft], found.map { it.fetch("InstallerType") })
  end

  def test_leaves_what_it_doesnt_take_to_a_person
    %w[invoice-x64-setup.exe invoice-x64.msi invoice-x64.msix invoice-windows-amd64.exe].each do |name|
      assert_equal "the release has #{name}, and #{Cutter::WinGet::ByHand::TAKEN}: #{Cutter::WinGet::ByHand::STEPS}",
                   refusal(name)
    end
  end

  def test_refuses_a_release_with_no_app_for_windows
    assert_equal "the release #{Cutter::WinGet::Installers::NONE}", refusal("invoice-0.4.0.gem")
  end

  def test_says_which_file_doesnt_state_its_processor
    assert_equal "the name of invoice-windows.zip doesn't state x64 or arm64", refusal("invoice-windows.zip")
  end

  def test_refuses_two_files_for_one_processor
    assert_equal "the release has more than one app for x64: invoice-x64-mingw-ucrt.zip, receipt-x64-mingw-ucrt.zip",
                 refusal(*ZIPS, "receipt-x64-mingw-ucrt.zip")
  end

  private

  def refusal(*) = assert_raises(Cutter::WinGet::Unready) { FIND.call(*) }.message
end
