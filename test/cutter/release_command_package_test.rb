# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"

class ReleaseCommandPackageTest < PackageCommandTestCase
  def test_sets_the_outputs_of_the_packages_release
    status = run_with

    assert_equal [0, "commit=#{SHA}\nversion=0.4.0\ntag=invoice/v0.4.0\npublished=true\nrecord=true\n"],
                 [status, outputs]
  end

  def test_titles_the_release_with_the_packages_prefix
    run_with

    assert_equal([["invoice/v0.4.0", "invoice 0.4.0"]], github.published.map { [it.tag, it.title] })
  end

  def test_takes_the_notes_from_the_packages_changelog_since_its_own_release
    run_with

    assert_equal "### Added\n\n- `invoice export` writes a CSV file.\n\n### Changed\n\n" \
                 "- **Breaking:** `invoice total` rounds to cents, where it kept every digit before.\n",
                 github.published.first.notes
  end

  def test_releases_the_other_package_from_its_own_changelog_and_release
    status = run_with("GITHUB_REF_NAME" => "receipt/v1.3.0")

    assert_equal [0, [["receipt/v1.3.0", "receipt 1.3.0", "### Added\n\n- `receipt print` prints it.\n"]]],
                 [status, github.published.map { [it.tag, it.title, it.notes] }]
  end

  def test_records_a_package_release_that_its_changelog_on_trunk_has_no_heading_for
    files = BillingRepository::HELD.fetch(:files).merge([BillingRepository::INVOICE, "trunk"] => "## [Unreleased]\n")
    github_with(releases: ["invoice/v0.3.2", "invoice/v0.4.0"], files:)

    assert_equal [0, "commit=#{SHA}\nversion=0.4.0\ntag=invoice/v0.4.0\npublished=false\nrecord=true\n"],
                 [run_with, outputs]
  end
end
