# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"

class ReleaseCommandPackageBranchUnreleasableTest < PackageCommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  NOTHING = "commit=\nversion=\ntag=\npublished=false\nrecord=false\n"
  OFF_TRUNK = "it is not on trunk, and Cutter releases a package's tag from a release branch only for a patch " \
              "from 1.0.0 on."
  ELSEWHERE = "6d4e5f0#{'0' * 33}".freeze
  ON_BRANCH = [BillingRepository::INVOICE_RELEASED, "5c3d4e0#{'0' * 33}", StepEnvironment::SHA].freeze

  def test_says_for_each_package_that_a_release_branch_releases_no_package
    github_with(trunk: BillingRepository::HELD.fetch(:trunk).first(2), branches: { "release/0.3" => ON_BRANCH })
    run_with(BRANCH.merge("GITHUB_REF_NAME" => "release/0.3"))

    assert_equal "4f2a9c1 can't release as invoice/v0.4.0: #{OFF_TRUNK}\n" \
                 "4f2a9c1 can't release as receipt/v1.3.0: #{OFF_TRUNK}\n", summary
  end

  def test_sets_no_output_for_the_one_package_a_release_branch_could_not_release
    github_with(trunk: BillingRepository::HELD.fetch(:trunk).first(2), branches: { "release/0.3" => ON_BRANCH })
    status = run_with(BRANCH.merge("GITHUB_REF_NAME" => "release/0.3", "CUTTER_PACKAGES" => "receipt/ #{receipt}\n"))

    assert_equal [0, NOTHING, ""], [status, outputs, annotations]
  end

  def test_says_a_packages_tag_that_exists_already_can_not_be_pushed_again
    github_with(tags: BillingRepository::HELD.fetch(:tags).merge("invoice/v0.4.0" => ELSEWHERE))
    run_with(BRANCH)

    assert_equal "4f2a9c1 can't release as invoice/v0.4.0: the tag invoice/v0.4.0 exists already.\n" \
                 "4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under " \
                 "Unreleased, under Added.\n", summary
  end

  def test_sets_no_output_for_the_one_package_whose_tag_exists_already
    github_with(tags: BillingRepository::HELD.fetch(:tags).merge("invoice/v0.4.0" => ELSEWHERE))
    status = run_with(BRANCH.merge("CUTTER_PACKAGES" => "invoice/ #{BillingRepository::INVOICE}\n"))

    assert_equal [0, NOTHING, ""], [status, outputs, annotations]
  end

  private

  def receipt = BillingRepository::RECEIPT
end
