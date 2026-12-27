# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_packages_test_case"

class VersionCommitPackagesTipTest < VersionPackagesTestCase
  include IssueChanges

  WRITTEN = ["chore: write receipt/v1.3.0 into the version files"].freeze

  def test_writes_the_other_package_and_files_an_issue_for_one_whose_file_is_gone_from_the_tip
    tip({ RECEIPT_GEM => version("1.2.0") })
    write

    assert_equal [WRITTEN, ["Cutter can't finish the release of `invoice/v0.4.0`"]], [pushed, filed_titles]
  end

  def test_writes_the_other_package_and_files_an_issue_for_one_that_declares_a_workflow_file
    declare_workflow_file
    write

    assert_equal [WRITTEN, ["Cutter can't finish the release of `invoice/v0.4.0`"]], [pushed, filed_titles]
  end

  def test_says_that_a_later_commit_changed_the_files_of_the_one_it_left_alone
    tip({ INVOICE_GEM => version("0.3.3"), RECEIPT_GEM => version("1.2.0") })
    write

    assert_equal ["invoice/v0.4.0 from 4f2a9c1: that commit's run decides",
                  "receipt/v1.3.0 from 4f2a9c1: it wrote receipt/v1.3.0 into them in c0ffee1 on trunk, and " \
                  "started ci.yml there"],
                 annotations.scan(/Cutter doesn't release (.*)$/).flatten.sort
  end

  def test_starts_the_workflow_once_when_the_tip_states_the_version_of_the_one_it_left_alone
    tip({ INVOICE_GEM => version("0.4.0"), RECEIPT_GEM => version("1.2.0") })
    write

    assert_equal [WRITTEN, [%w[ci.yml trunk]]], [pushed, started]
  end

  private

  def declare_workflow_file
    path = ".github/workflows/invoice.yml"
    stand({ path => version("0.3.2"), RECEIPT_GEM => version("1.2.0") }, settings: PACKAGES.sub(INVOICE_GEM, path))
  end
end
