# frozen_string_literal: true

require "test_helper"
require "support/invoice_formula"
require "support/invoice_release"

class HomebrewFormulaBehindTest < Minitest::Test
  NEXT = InvoiceRelease.of("v1.3.0")
  # A formula's name, a version, and whether the version belongs in it.
  BELONGING = [["invoice", "2.0.0", true], ["invoice", "1.2.0", false], ["invoice", "1.1.9", false],
               ["invoice@1", "1.9.0", true], ["invoice@1", "2.0.0", false], ["invoice@1.2", "1.2.9", true],
               ["invoice@1.2", "1.3.0", false], ["invoice@1.20", "1.2.1", false]].freeze

  def test_is_behind_only_a_version_that_its_name_gives
    found = BELONGING.map do |name, version, _|
      release = InvoiceRelease.of("v#{version}")
      [name, version, InvoiceFormula.of(name:).standing(release).behind?(release.version)]
    end

    assert_equal BELONGING, found
  end

  def test_is_behind_the_version_that_only_some_of_its_addresses_have
    formula = InvoiceFormula.with("v1.2.0/invoice-x86", "v1.3.0/invoice-x86")

    assert formula.standing(NEXT).behind?(NEXT.version)
  end
end
