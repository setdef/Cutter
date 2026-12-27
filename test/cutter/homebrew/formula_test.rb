# frozen_string_literal: true

require "test_helper"
require "support/invoice_formula"
require "support/invoice_release"

class HomebrewFormulaTest < Minitest::Test
  NEXT = InvoiceRelease.of("v1.3.0", *InvoiceFormula::FILES)

  def test_puts_in_the_releases_addresses_and_hashes_and_keeps_every_other_byte
    wanted = { "v1.2.0" => "v1.3.0", "a" * 64 => "0" * 64, "b" * 64 => "1" * 64 }

    assert_equal InvoiceFormula::TEXT.gsub(Regexp.union(wanted.keys), wanted), InvoiceFormula.of.at(NEXT).text
  end

  def test_puts_the_version_in_a_files_name_and_in_a_version_line
    before, after = %w[1.2.0 1.3.0].map do |version|
      InvoiceFormula.stating(%(version "#{version}"), InvoiceFormula.address("v#{version}/invoice-#{version}.tar.gz"),
                             %(sha256 "#{'0' * 64}"))
    end

    assert_equal after.text, before.at(InvoiceRelease.of("v1.3.0", "invoice-1.3.0.tar.gz")).text
  end

  def test_takes_out_the_count_of_the_versions_rebuilds
    refute_includes InvoiceFormula.with(%("MIT"\n), %("MIT"\n  revision 2\n)).at(NEXT).text, "revision"
  end

  def test_keeps_a_character_of_several_bytes
    assert_includes InvoiceFormula.with("Sends invoices", "Sends “invoices”").at(NEXT).text, "Sends “invoices”\"\n"
  end

  def test_keeps_the_form_of_a_packages_slash
    release = InvoiceRelease.of("pdf/v1.3.0", *InvoiceFormula::FILES)

    ["pdf%2Fv", "pdf/v"].each do |lead|
      assert_includes InvoiceFormula.with("v1.2.0", "#{lead}1.2.0").at(release).text, "/#{lead}1.3.0/invoice-arm64"
    end
  end
end
