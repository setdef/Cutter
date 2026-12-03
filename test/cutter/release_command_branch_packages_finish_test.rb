# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"

class ReleaseCommandBranchPackagesFinishTest < PackageCommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  RECORDED = "## [Unreleased]\n\n## [0.3.2] - 2026-11-01\n"
  UNRECORDED = "## [Unreleased]\n"
  RECEIPT_COMMIT = "5c3d4e0#{'0' * 33}".freeze

  def test_finishes_the_first_package_whose_release_is_unfinished_and_no_other
    finish(invoice: UNRECORDED, receipt: UNRECORDED)

    assert_equal [["record-tag=invoice/v0.3.2\n"], 1], [outputs.lines.grep(/\Arecord-tag/), published_lines]
  end

  def test_finishes_the_next_package_once_the_first_packages_release_is_finished
    finish(invoice: RECORDED, receipt: UNRECORDED)

    assert_includes summary, "GitHub has published receipt/v1.2.0 of #{RECEIPT_COMMIT}"
  end

  private

  def finish(invoice:, receipt:)
    files = BillingRepository::HELD.fetch(:files).merge([BillingRepository::INVOICE, "trunk"] => invoice,
                                                        [BillingRepository::RECEIPT, "trunk"] => receipt)
    github_with(files:)
    run_with(BRANCH)
  end

  def published_lines = summary.lines.grep(/GitHub has published/).size
end
