# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"
require "support/package_patch_repository"

class ReleaseCommandPackageReleaseBranchMinorTest < PackageCommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "invoice/release/1.0" }.freeze
  NOTHING = "commit=\nversion=\ntag=\npublished=false\nrecord=false\n"
  # A new feature, which would be a minor release, on the release branch.
  FEATURE = "#{PatchChangelog::RELEASED}- `invoice import` reads a CSV file.\n".freeze

  def test_says_a_minor_release_can_not_come_from_a_packages_release_branch
    held = PackagePatchRepository::UNTAGGED
    github_with(**held, files: held.fetch(:files).merge([BillingRepository::INVOICE, SHA] => FEATURE))
    status = run_with(BRANCH)

    assert_equal [0, "4f2a9c1 can't release as invoice/v1.1.0: it is not on trunk, and Cutter releases a package's " \
                     "tag from a release branch only for a patch from 1.0.0 on.\n", NOTHING],
                 [status, summary, outputs]
  end
end
