# frozen_string_literal: true

require "test_helper"
require "support/invoice_manifest"
require "support/invoice_release"

class ScoopManifestStandingTest < Minitest::Test
  RELEASE = InvoiceRelease.of("v1.3.0", *InvoiceManifest::FILES)

  def test_stands_at_its_version
    assert_equal "1.2.0", InvoiceManifest.of.standing(RELEASE).to_s
    assert_equal "1.4.0", InvoiceManifest.with('"version": "1.2.0"', '"version": "1.4.0"').standing(RELEASE).to_s
  end

  def test_is_no_manifest_of_a_project_whose_addresses_it_lacks
    ["{}", '{"version": "1.2.0", "architecture": "none"}', "not JSON", "[1]", '"text"'].each do |text|
      refute_predicate InvoiceManifest.of(text).standing(RELEASE), :any?, text
    end
    refute_predicate InvoiceManifest.of.standing(InvoiceRelease.of("v1.3.0", repository: "acme/billing")), :any?
  end

  def test_names_itself_by_its_file
    assert_equal "invoice", InvoiceManifest.of.name
  end
end
