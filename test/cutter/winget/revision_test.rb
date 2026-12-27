# frozen_string_literal: true

require "test_helper"
require "cutter/winget/revision"
require "support/winget_files"

class WinGetRevisionTest < Minitest::Test
  ASSETS = WinGetFiles.assets("invoice-0.4.0-x64.zip", "invoice-arm64.zip")

  RAISE = ->(text, assets = ASSETS) { Cutter::WinGet::Revision.new("0.3.0", "0.4.0", assets).of(text) }

  INSTALLER = <<~YAML.freeze
    # Kept by hand.
    PackageIdentifier: Acme.Invoice
    PackageVersion: 0.3.0
    InstallerType: zip
    Installers:
      - Architecture: x64
        InstallerUrl: https://github.com/Acme/Invoice/releases/download/v0.3.0/invoice-0.3.0-x64.zip
        InstallerSha256: #{'0F' * 32}
        NestedInstallerFiles:
          - RelativeFilePath: invoice-0.3.0\\invoice.exe
      - Architecture: arm64
        InstallerSha256: #{'1E' * 32}
        InstallerUrl: "https://github.com/Acme/Invoice/releases/download/v0.3.0/invoice-arm64.zip"
    ManifestVersion: 1.12.0
  YAML

  RAISED = <<~YAML.freeze
    # Kept by hand.
    PackageIdentifier: Acme.Invoice
    PackageVersion: 0.4.0
    InstallerType: zip
    Installers:
      - Architecture: x64
        InstallerUrl: https://github.com/acme/invoice/releases/download/v0.4.0/invoice-0.4.0-x64.zip
        InstallerSha256: #{'AB' * 32}
        NestedInstallerFiles:
          - RelativeFilePath: invoice-0.4.0\\invoice.exe
      - Architecture: arm64
        InstallerSha256: #{'AB' * 32}
        InstallerUrl: "https://github.com/acme/invoice/releases/download/v0.4.0/invoice-arm64.zip"
    ManifestVersion: 1.12.0
  YAML

  LOCALE = <<~YAML
    PackageVersion: 0.3.0
    ShortDescription: Prints invoices since 0.3.0
    ReleaseNotes: |-
      Fixed a typo.

      Thanks!
    ReleaseDate: 2026-12-01
    ReleaseNotesUrl: https://github.com/acme/invoice/releases/tag/v0.3.0
    Moniker: invoice
  YAML

  def test_follows_a_version_after_a_period_in_a_files_name
    old = INSTALLER.gsub("invoice-0.3.0-x64", "Invoice.0.3.0.x64")
    assets = WinGetFiles.assets("Invoice.0.4.0.x64.zip", "invoice-arm64.zip")

    assert_equal RAISED.gsub("invoice-0.4.0-x64", "Invoice.0.4.0.x64"), RAISE.call(old, assets)
  end

  def test_raises_the_version_the_addresses_and_the_hashes_alone
    assert_equal RAISED, RAISE.call(INSTALLER)
  end

  def test_leaves_what_people_read_and_drops_the_notes_of_the_version_before
    assert_equal <<~YAML, RAISE.call(LOCALE)
      PackageVersion: 0.4.0
      ShortDescription: Prints invoices since 0.3.0
      ReleaseNotesUrl: https://github.com/acme/invoice/releases/tag/v0.4.0
      Moniker: invoice
    YAML
  end

  def test_leaves_a_longer_version_that_holds_the_one_before
    assert_equal "DisplayVersion: 10.3.0.1\n", RAISE.call("DisplayVersion: 10.3.0.1\n")
  end

  def test_refuses_a_release_without_a_file_that_the_package_installs
    assert_equal "the release v0.4.0 has no file invoice-arm64.zip",
                 refusal(INSTALLER, WinGetFiles.assets("invoice-0.4.0-x64.zip"))
  end

  def test_refuses_the_package_of_another_project
    address = "https://github.com/acme/receipt/releases/download/v0.3.0/invoice-0.3.0-x64.zip"

    assert_equal "the package installs #{address}, which is no file of a release of acme/invoice",
                 refusal(INSTALLER.gsub("Acme/Invoice", "acme/receipt"))
  end

  def test_refuses_an_address_without_a_hash
    assert_equal "the package's manifest has an address without a hash",
                 refusal(INSTALLER.sub(/^ *InstallerSha256.*\n/, ""))
  end

  def test_refuses_an_installer_that_states_more_than_its_version
    assert_equal "WinGet has the package as an installer of the type msi: #{Cutter::WinGet::ByHand::STEPS}",
                 refusal(INSTALLER.sub("zip", "msi"))
  end

  private

  def refusal(text, assets = ASSETS) = assert_raises(Cutter::WinGet::Unready) { RAISE.call(text, assets) }.message
end
