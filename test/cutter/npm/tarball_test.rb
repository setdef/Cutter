# frozen_string_literal: true

require "test_helper"
require "digest"
require "cutter/npm/tarball"
require "support/artifact_folder"
require "support/npm_tarball"

class NpmTarballTest < Minitest::Test
  MANIFEST = { "name" => "@acme/invoice", "version" => "0.4.0" }.freeze
  NAME = "invoice.tgz"
  NO_TAR = "invoice.tgz is no gzipped tar"
  BROKEN = { "not gzip" => NO_TAR, Zlib.gzip("not a tar" * 100) => NO_TAR,
             NpmTarball.holding("package/index.js" => "") => "invoice.tgz holds no package.json" }.freeze

  def test_reads_the_name_and_version_its_package_json_states
    manifest = opened(NpmTarball.of(MANIFEST), &:manifest)

    assert_equal %w[@acme/invoice 0.4.0], [manifest.name, manifest.version]
  end

  def test_reads_a_package_whose_folder_has_another_name
    assert_equal "@acme/invoice", opened(NpmTarball.of(MANIFEST, folder: "invoice")) { it.manifest.name }
  end

  def test_passes_over_a_package_json_further_in
    bytes = NpmTarball.holding("package/lib/package.json" => "{}", "package/package.json" => JSON.generate(MANIFEST))

    assert_equal "0.4.0", opened(bytes) { it.manifest.version }
  end

  def test_gives_the_integrity_that_npm_works_out_for_the_same_bytes
    bytes = NpmTarball.of(MANIFEST)

    assert_equal "sha512-#{Digest::SHA512.base64digest(bytes)}", opened(bytes, &:integrity)
  end

  def test_refuses_a_file_that_is_no_package
    BROKEN.each { |bytes, message| assert_equal message, refusal(bytes) }
  end

  def test_says_which_file_states_a_name_npm_doesnt_take
    assert_equal 'invoice.tgz states a name that npm takes for no package: "../x"',
                 refusal(NpmTarball.of({ "name" => "../x" }))
  end

  private

  def refusal(bytes) = assert_raises(Cutter::Npm::Unreadable) { opened(bytes, &:manifest) }.message

  def opened(bytes) = ArtifactFolder.open(NAME => bytes) { yield Cutter::Npm::Tarball.new(File.join(it, NAME)) }
end
