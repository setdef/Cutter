# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"
require "support/package_patch_repository"

class ReleaseCommandPackageReleaseBranchTest < PackageCommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "invoice/release/1.0" }.freeze
  ELSEWHERE = "6d4e5f0#{'0' * 33}".freeze

  def test_says_which_release_the_commit_on_a_packages_release_branch_would_make
    github_with(**PackagePatchRepository::UNTAGGED)
    status = run_with(BRANCH)

    assert_equal [0, "4f2a9c1 would release as invoice/v1.0.1: gems/invoice/CHANGELOG.md lists 1 new entry under " \
                     "Unreleased, under Fixed.\n"], [status, summary]
  end

  def test_sets_the_outputs_of_the_one_package_whose_branch_it_is
    github_with(**PackagePatchRepository::UNTAGGED)
    run_with(BRANCH)

    assert_equal "commit=#{SHA}\nversion=1.0.1\ntag=invoice/v1.0.1\npublished=false\nrecord=false\n", outputs
  end

  def test_says_nothing_of_the_other_package
    github_with(**PackagePatchRepository::UNTAGGED)
    run_with(BRANCH)

    assert_equal 1, summary.lines.size
  end

  def test_does_not_count_a_tag_of_the_version_on_the_commit_itself_against_it
    github_with(**PackagePatchRepository::HELD)
    run_with(BRANCH)

    assert_equal "4f2a9c1 would release as invoice/v1.0.1: gems/invoice/CHANGELOG.md lists 1 new entry under " \
                 "Unreleased, under Fixed.\n", summary
  end

  def test_says_a_tag_that_exists_on_another_commit_can_not_be_pushed_again
    tags = PackagePatchRepository::HELD.fetch(:tags).merge("invoice/v1.0.1" => ELSEWHERE)
    github_with(**PackagePatchRepository::HELD, tags:)
    run_with(BRANCH)

    assert_equal "4f2a9c1 can't release as invoice/v1.0.1: the tag invoice/v1.0.1 exists already.\n", summary
  end

  def test_previews_nothing_on_a_branch_of_a_prefix_the_input_lacks_and_asks_for_the_mainline_branch
    status = run_with(BRANCH.merge("GITHUB_REF_NAME" => "ledger/release/1.0"))

    assert_equal [0, %i[file file branch_commit]], [status, github.requests]
  end

  def test_says_the_package_release_branches_it_previews_on_a_branch_of_a_prefix_the_input_lacks
    run_with(BRANCH.merge("GITHUB_REF_NAME" => "ledger/release/1.0"))

    assert_equal "Cutter previews nothing for the branch ledger/release/1.0, since it previews only trunk, " \
                 "a release/X.Y branch, invoice/release/X.Y, or receipt/release/X.Y.\n",
                 summary
  end
end
