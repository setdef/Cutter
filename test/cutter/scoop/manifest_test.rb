# frozen_string_literal: true

require "test_helper"
require "support/invoice_manifest"
require "support/invoice_release"

class ScoopManifestTest < Minitest::Test
  RELEASE = InvoiceRelease.of("v1.3.0", *InvoiceManifest::FILES)
  # What the release changes: each version, address, and hash of the
  # project's, and the folder that has the version in its name.
  UPDATED = InvoiceManifest::TEXT.gsub('"version": "1.2.0"', '"version": "1.3.0"')
                                 .gsub("v1.2.0", "v1.3.0").gsub("invoice-1.2.0", "invoice-1.3.0")
                                 .sub("a" * 64, "0" * 64).sub("sha256:#{'b' * 64}", "1" * 64).freeze

  def test_puts_in_the_release_and_keeps_every_other_byte
    assert_equal UPDATED, InvoiceManifest.of.at(RELEASE).text
  end

  def test_keeps_windows_line_ends_and_a_mark_at_the_start
    marked = "\uFEFF#{InvoiceManifest::TEXT.gsub("\n", "\r\n")}"

    assert_equal "\uFEFF#{UPDATED.gsub("\n", "\r\n")}", InvoiceManifest.of(marked).at(RELEASE).text
  end

  def test_reads_an_address_written_with_escaped_slashes
    escaped = InvoiceManifest.with("https://github.com/", 'https:\/\/github.com\/')

    assert_equal "1.2.0", escaped.standing(RELEASE).to_s
    assert_includes escaped.at(RELEASE).text, '"url": "https://github.com/acme/invoice/releases/download/v1.3.0/'
  end

  def test_leaves_a_version_alone_that_is_the_releases
    assert_equal UPDATED, InvoiceManifest.with('"version": "1.2.0"', '"version": "1.3.0"').at(RELEASE).text
  end

  def test_updates_a_manifest_that_states_no_version
    bare = InvoiceManifest.with('"version": "1.2.0",', "")

    assert_equal "1.3.0", bare.at(RELEASE).standing(RELEASE).to_s
  end

  def test_puts_the_release_in_an_address_with_a_fragment_and_keeps_it
    # Scoop takes what follows "#/" as the name of the download.
    renamed = InvoiceManifest.with('mingw-ucrt.zip",', 'mingw-ucrt.zip#/dl.zip",')

    assert_equal UPDATED.sub('mingw-ucrt.zip",', 'mingw-ucrt.zip#/dl.zip",'), renamed.at(RELEASE).text
  end

  def test_leaves_a_file_that_is_no_json_as_it_is
    assert_equal "not JSON", InvoiceManifest.of("not JSON").at(RELEASE).text
  end
end
