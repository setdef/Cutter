# frozen_string_literal: true

require "test_helper"
require "cutter/scoop/first_manifest"
require "support/fixtures"
require "support/invoice_release"
require "support/recipe_server"

class ScoopFirstManifestTest < Minitest::Test
  # Scoop's own check found nothing in this one.
  FIXTURE = Fixtures.new("scoop").path("fledge.json.txt")
  FILES = %w[invoice-aarch64-mingw-ucrt.zip invoice-x64-mingw-ucrt.zip].freeze

  def self.of(*names, **said)
    project = Cutter::Recipes::Project.new(RecipeServer::SAID.merge(said.transform_keys(&:to_s)))
    Cutter::Scoop::FirstManifest.all(project, InvoiceRelease.of("v1.3.0", *names)).map { it.manifest("bucket") }
  end

  def test_writes_a_manifest_that_scoops_check_passed
    assert_equal File.read(FIXTURE), ScoopFirstManifestTest.of(*FILES).fetch(0).text
  end

  def test_writes_none_of_a_file_whose_name_has_the_releases_version
    manifests = ScoopFirstManifestTest.of(FILES.last, "invoice-kit-1.3.0-x64-mingw-ucrt.zip")

    assert_equal %w[bucket/invoice.json], manifests.map(&:path)
  end

  def test_writes_one_for_each_program
    paths = ScoopFirstManifestTest.of("invoice-x64-mingw-ucrt.zip", "PDF-export-x64-mingw-ucrt.zip").map(&:path)

    assert_equal %w[bucket/invoice.json bucket/pdf-export.json], paths
  end

  def test_writes_none_for_files_that_scoop_installs_nothing_from
    assert_empty ScoopFirstManifestTest.of("invoice-1.3.0.gem", "invoice-x86_64-linux.tar.gz", "SHA256SUMS")
  end

  def test_says_that_it_doesnt_know_a_license_that_github_cant_tell
    text = ScoopFirstManifestTest.of(FILES.first, license: nil, description: nil).fetch(0).text

    assert_includes text, '"license": "Unknown"'
    refute_includes text, "description"
  end
end
