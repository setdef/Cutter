# frozen_string_literal: true

require "test_helper"
require "support/first_formulas"
require "support/fixtures"

class HomebrewFirstFormulaTest < Minitest::Test
  # Homebrew's own check found nothing in any of the fixtures. When you change
  # what Cutter writes, put them through it again, as "The first recipe" in
  # docs/contributors/design/release.md says.
  FIXTURES = Fixtures.new("homebrew")
  PLATFORMS = { "every" => %w[arm64-darwin x86_64-darwin x86_64-linux aarch64-linux],
                "fledge" => %w[arm64-darwin x86_64-linux aarch64-linux], "macos" => %w[arm64-darwin x86_64-darwin],
                "macos_arm" => %w[arm64-darwin], "linux" => %w[x86_64-linux aarch64-linux],
                "linux_intel" => %w[x86_64-linux], "one_of_each" => %w[x86_64-darwin aarch64-linux] }.freeze
  LINUX = "invoice-x86_64-linux.tar.gz"

  def test_writes_a_formula_that_homebrews_check_passed_for_each_set_of_archives
    PLATFORMS.each do |name, platforms|
      release = InvoiceRelease.of("v1.3.0", *platforms.map { "invoice-#{it}.tar.gz" })

      assert_equal File.read(FIXTURES.path("#{name}.rb.txt")), FirstFormulas.of(release).fetch(0).text
    end
  end

  def test_writes_none_of_a_file_whose_name_has_the_releases_version
    # 1.3.01 only holds the digits of 1.3.0, so it is part of a name.
    names = %w[invoice-kit-1.3.0 invoice-v1.3.0 kit-1.3.01].map { "#{it}-x86_64-linux.tar.gz" }
    release = InvoiceRelease.of("v1.3.0", LINUX, *names)

    assert_equal %w[Formula/invoice.rb Formula/kit-1.3.01.rb], FirstFormulas.of(release).map(&:path)
  end

  def test_writes_one_for_each_program
    release = InvoiceRelease.of("v1.3.0", LINUX, "PDF-export-x86_64-linux.tar.gz")

    assert_equal %w[Formula/invoice.rb Formula/pdf-export.rb], FirstFormulas.of(release).map(&:path)
  end

  def test_names_the_class_as_homebrew_reads_it_from_the_file
    { "PDF-export" => "PdfExport", "g++" => "Gxx", "pdf_v1.x" => "PdfV1X" }.each do |program, name|
      assert_match(/\Aclass #{name} < Formula$/, FirstFormulas.text("#{program}-x86_64-linux.tar.gz"))
    end
  end

  def test_writes_none_for_files_that_homebrew_installs_nothing_from
    release = InvoiceRelease.of("v1.3.0", "invoice-1.3.0.gem", "invoice-x64-mingw-ucrt.zip",
                                "invoice-x86_64-linux-musl.tar.gz", "7up-x86_64-linux.tar.gz", "SHA256SUMS")

    assert_empty FirstFormulas.of(release)
  end

  def test_leaves_out_a_license_that_github_cant_tell
    [nil, { "spdx_id" => "NOASSERTION" }, { "spdx_id" => "GPL-3.0" }].each do |license|
      refute_includes FirstFormulas.text(LINUX, "license" => license), "license"
    end
  end

  def test_describes_a_project_with_no_description_by_its_repository
    assert_includes FirstFormulas.text(LINUX, "description" => nil), %(desc "Program from acme/invoice"\n)
  end

  def test_writes_a_packages_tag_as_github_does_in_an_address
    assert_includes FirstFormulas.of(InvoiceRelease.of("pdf/v1.3.0", LINUX)).fetch(0).text,
                    "/download/pdf%2Fv1.3.0/invoice-x86_64-linux.tar.gz"
  end
end
