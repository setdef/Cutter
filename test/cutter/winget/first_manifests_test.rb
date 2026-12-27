# frozen_string_literal: true

require "test_helper"
require "cutter/winget/first_manifests"
require "cutter/winget/identifier"
require "support/winget_files"

class WinGetFirstManifestsTest < Minitest::Test
  ABOUT = { address: "https://github.com/acme/invoice", description: "Prints: invoices", license: "MIT" }.freeze
  PACKAGE = Cutter::WinGet::Identifier.new("Acme.Invoice")
  SHARED = %w[PackageIdentifier PackageVersion ManifestType ManifestVersion].freeze
  READ = ->(name) { YAML.safe_load(WRITE.call.fetch(name)) }
  WRITE = lambda do |**about|
    Cutter::WinGet::FirstManifests.new(PACKAGE, "0.4.0", { **ABOUT, **about })
                                  .to_h(WinGetFiles.whole(["invoice-x64-mingw-ucrt.zip"]), WinGetFiles.contents)
  end

  def test_states_the_package_and_its_version
    assert_equal <<~YAML, WRITE.call.fetch("Acme.Invoice.yaml")
      # yaml-language-server: $schema=https://aka.ms/winget-manifest.version.1.28.0.schema.json
      PackageIdentifier: Acme.Invoice
      PackageVersion: 0.4.0
      DefaultLocale: en-US
      ManifestType: version
      ManifestVersion: 1.28.0
    YAML
  end

  def test_describes_the_app_as_its_repository_does
    assert_equal({ "PackageLocale" => "en-US", "Publisher" => "Acme", "PackageName" => "Invoice",
                   "PackageUrl" => "https://github.com/acme/invoice", "License" => "MIT",
                   "ShortDescription" => "Prints: invoices" },
                 READ.call("Acme.Invoice.locale.en-US.yaml").except(*SHARED))
  end

  def test_refuses_a_repository_with_no_description
    assert_equal "https://github.com/acme/invoice has no description of 3 to 256 characters, which WinGet shows people",
                 refusal(description: "")
  end

  def test_refuses_a_repository_with_no_license
    assert_equal "GitHub finds no license in https://github.com/acme/invoice, and WinGet asks for one",
                 refusal(license: "")
  end

  def test_lists_the_files_of_the_release
    installers = READ.call("Acme.Invoice.installer.yaml").fetch("Installers")

    assert_equal(["x64"], installers.map { it.fetch("Architecture") })
  end

  private

  def refusal(**) = assert_raises(Cutter::WinGet::Unready) { WRITE.call(**) }.message
end
