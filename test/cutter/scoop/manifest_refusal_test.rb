# frozen_string_literal: true

require "test_helper"
require "support/invoice_manifest"
require "support/invoice_release"

class ScoopManifestRefusalTest < Minitest::Test
  RELEASE = InvoiceRelease.of("v1.3.0", *InvoiceManifest::FILES)

  def test_refuses_a_release_that_lacks_a_file_it_installs
    error = assert_raises(Cutter::Unpublishable) do
      InvoiceManifest.of.at(InvoiceRelease.of("v1.3.0", "invoice-x64-mingw-ucrt.zip"))
    end

    assert_equal "the release v1.3.0 has no file invoice-1.3.0-arm64.zip", error.message
  end

  def test_refuses_an_address_without_a_hash
    error = assert_raises(Cutter::Unpublishable) do
      InvoiceManifest.with(%("hash": "#{'a' * 64}",), '"hash": 5,').at(RELEASE)
    end

    assert_match(/invoice-x64-mingw-ucrt\.zip has no hash\z/, error.message)
  end
end
