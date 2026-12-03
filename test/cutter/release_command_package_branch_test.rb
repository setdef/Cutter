# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"

class ReleaseCommandPackageBranchTest < PackageCommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  NOTHING = "commit=\nversion=\ntag=\npublished=false\nrecord=false\n"

  def test_says_for_each_package_which_release_the_commit_would_make_and_sets_no_one_in_the_outputs
    status = run_with(BRANCH)

    assert_equal [0, NOTHING], [status, outputs]
    assert_equal "4f2a9c1 would release as invoice/v0.4.0: gems/invoice/CHANGELOG.md lists 2 new entries under " \
                 "Unreleased, one of them under Added and one under Changed.\n" \
                 "4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under " \
                 "Unreleased, under Added.\n", summary
  end

  def test_sets_the_outputs_of_the_one_package_named
    run_with(BRANCH.merge("CUTTER_PACKAGES" => "receipt/ #{BillingRepository::RECEIPT}\n"))

    assert_equal "commit=#{SHA}\nversion=1.3.0\ntag=receipt/v1.3.0\npublished=false\nrecord=false\n", outputs
  end

  def test_warns_of_each_packages_changelog_it_can_not_read
    run_with(BRANCH.merge("CUTTER_PACKAGES" => "#{BillingRepository::PACKAGES}ledger/ gems/ledger/CHANGELOG.md\n"))

    assert_equal "::warning::gems/ledger/CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your " \
                 "changelog's path\n", annotations
  end
end
