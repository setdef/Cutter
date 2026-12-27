# frozen_string_literal: true

require "test_helper"
require "support/invoice_formula"
require "support/invoice_release"

class HomebrewFormulaRefusedTest < Minitest::Test
  NEXT = InvoiceRelease.of("v1.3.0", *InvoiceFormula::FILES)

  def test_refuses_a_release_that_lacks_a_file
    assert_equal "the release v1.3.0 has no file invoice-x86_64-linux.tar.gz",
                 refusal(InvoiceFormula.of, InvoiceRelease.of("v1.3.0", InvoiceFormula::FILES.first))
  end

  def test_refuses_an_address_with_no_hash_after_it
    assert_equal "https://github.com/acme/invoice/releases/download/v1.2.0/a.zip has no sha256 after it",
                 refusal(InvoiceFormula.stating(InvoiceFormula.address("v1.2.0/a.zip"), "sha256 pick"), NEXT)
  end

  def test_refuses_a_formula_with_bottles
    formula = InvoiceFormula.with("  on_macos", "  bottle do\n    sha256 x: \"d\"\n  end\n\n  on_macos")

    assert_match(/\AFormula.invoice\.rb has a bottle block/, refusal(formula, NEXT))
  end

  private

  def refusal(formula, release)
    @refusal ||= assert_raises(Cutter::Unpublishable) { formula.at(release) }.message
  end
end
