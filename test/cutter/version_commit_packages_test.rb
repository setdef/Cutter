# frozen_string_literal: true

require "test_helper"
require "support/version_packages_test_case"

class VersionCommitPackagesTest < VersionPackagesTestCase
  def test_writes_every_packages_version_in_one_commit
    run_untagged({}, record: { tags: [] })
    pushed = checkout.pushed.map { [it.message, it.files.values] }

    assert_equal [["chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files",
                   [version("0.4.0"), version("1.3.0")]]], pushed
  end

  def test_writes_only_the_packages_whose_files_a_later_commit_left_alone
    tip({ INVOICE_GEM => version("0.3.2"), RECEIPT_GEM => version("1.2.1") })
    run_untagged({}, record: { tags: [] })

    assert_equal ["chore: write invoice/v0.4.0 into the version files"], checkout.pushed.map(&:message)
  end
end
