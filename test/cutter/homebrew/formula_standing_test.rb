# frozen_string_literal: true

require "test_helper"
require "support/invoice_formula"
require "support/invoice_release"

class HomebrewFormulaStandingTest < Minitest::Test
  NEXT = InvoiceRelease.of("v1.3.0")
  PACKAGE = InvoiceRelease.of("pdf/v1.3.0")

  def test_has_the_highest_version_of_the_projects_addresses
    { "v1.2.0" => "1.2.0", "v1.10.0" => "1.10.0" }.each do |tag, version|
      assert_equal version, InvoiceFormula.with("v1.2.0/invoice-x86", "#{tag}/invoice-x86").standing(NEXT).to_s
    end
  end

  def test_reads_an_owner_in_any_case
    assert_equal "1.2.0", InvoiceFormula.of.standing(InvoiceRelease.of("v1.3.0", repository: "Acme/Invoice")).to_s
  end

  def test_has_no_version_of_another_project
    [PACKAGE, InvoiceRelease.of("v1.3.0", repository: "acme/billing")].each do |release|
      refute_predicate InvoiceFormula.of.standing(release), :any?
    end
  end

  def test_has_no_version_of_an_address_that_the_formula_works_out_or_of_a_tag_cutter_never_makes
    ["v\#{version}", "nightly"].each do |tag|
      refute_predicate InvoiceFormula.with("v1.2.0", tag).standing(NEXT), :any?
    end
  end

  def test_reads_a_packages_addresses_with_its_slash_in_either_form
    ["pdf%2Fv1.2.0", "pdf/v1.2.0"].map { InvoiceFormula.with("v1.2.0", it) }.each do |formula|
      assert_equal ["1.2.0", ""], [formula.standing(PACKAGE).to_s, formula.standing(NEXT).to_s]
    end
  end
end
