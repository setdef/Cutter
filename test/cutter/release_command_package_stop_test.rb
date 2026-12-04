# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"

class ReleaseCommandPackageStopTest < PackageCommandTestCase
  INVOICE_RELEASED = BillingRepository::INVOICE_RELEASED

  def test_stops_a_tag_of_no_packages_prefix
    assert_equal [1, "v0.4.0 starts with no package's tag prefix: invoice/ or receipt/\n"],
                 [run_with("GITHUB_REF_NAME" => "v0.4.0"), summary]
  end

  def test_stops_a_version_the_packages_changelog_does_not_call_for
    run_with("GITHUB_REF_NAME" => "invoice/v0.3.3")

    assert_equal "gems/invoice/CHANGELOG.md at 4f2a9c1 calls for invoice/v0.4.0, not invoice/v0.3.3\n", summary
  end

  def test_stops_a_package_tag_off_trunk
    github_with(trunk: [INVOICE_RELEASED], branches: { "release/0.4" => [SHA] })
    run_with

    assert_equal "invoice/v0.4.0 points at 4f2a9c1, which is not on trunk, and Cutter releases a package's tag " \
                 "from a release branch only for a patch from 1.0.0 on\n", summary
  end

  def test_stops_a_package_patch_tag_on_the_projects_release_branch
    # A project's v1.0.1 may be released from release/1.0; a package's comes from its prefix's.
    github_with(trunk: [INVOICE_RELEASED], branches: { "release/1.0" => [INVOICE_RELEASED, SHA] })
    run_with("GITHUB_REF_NAME" => "invoice/v1.0.1")

    assert_equal "invoice/v1.0.1 points at 4f2a9c1, which is on neither trunk nor invoice/release/1.0\n", summary
  end

  def test_stops_a_package_release_published_and_recorded
    files = BillingRepository::HELD.fetch(:files).merge([BillingRepository::INVOICE, "trunk"] => "## [0.4.0]\n")
    github_with(releases: ["invoice/v0.3.2", "invoice/v0.4.0"], files:)
    run_with

    assert_equal "GitHub has a release invoice/v0.4.0 already, and its record is finished, so this run has " \
                 "nothing left to do\n", summary
  end

  def test_stops_on_a_packages_input_it_cannot_read
    branch = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }

    assert_equal([1, 1], [{}, branch].map { run_with(it.merge("CUTTER_PACKAGES" => "invoice/\n")) })
    assert_equal %i[file file], github.requests
  end
end
