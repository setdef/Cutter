# frozen_string_literal: true

require "test_helper"
require "support/trigger_test_case"

class TriggerPackageBranchTest < TriggerTestCase
  def test_runs_for_a_branch_of_fixes_to_one_minor_version_of_a_package
    assert_equal [nil, nil], notices(%w[invoice/release/1.0 gems/receipt/release/2.3], PACKAGES)
  end

  def test_previews_nothing_for_a_package_branch_of_a_prefix_the_input_lacks
    names = %w[ledger/release/1.0 gems/release/1.0 gems/invoice/release/1.0]

    assert_equal names, unpreviewed(names, PACKAGES)
  end

  def test_gives_a_package_branch_to_the_prefix_it_ends_with
    assert_equal [nil, nil], notices(%w[a/release/1.0 a/b/release/1.0], "a/ a/CHANGELOG.md\na/b/ a/b/CHANGELOG.md\n")
  end

  def test_previews_nothing_for_a_branch_under_a_prefix_that_is_only_the_start_of_its_package
    assert_equal %w[a/b/release/1.0], unpreviewed(%w[a/b/release/1.0], "a/ a/CHANGELOG.md\n")
  end

  def test_previews_nothing_for_a_package_branch_whose_name_goes_past_the_two_numbers
    names = ["invoice/release/1.0.1", "invoice/release/1.0-fix", "invoice/release/1.0/next",
             "invoice/release/1.0\ninvoice/release/1.1", "xinvoice/release/1.0", "invoice/release/1",
             "invoice/release/01.0", "invoice/release/", "invoice/", "invoice"]

    assert_equal names, unpreviewed(names, PACKAGES)
  end

  def test_lists_each_packages_release_branch_in_what_it_previews
    assert_equal "Cutter previews nothing for the branch feature/csv, since it previews only trunk, " \
                 "a release/X.Y branch, invoice/release/X.Y, or gems/receipt/release/X.Y.",
                 notices(%w[feature/csv], PACKAGES).first
  end
end
