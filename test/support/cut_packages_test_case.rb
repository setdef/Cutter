# frozen_string_literal: true

require "support/billing_repository"
require "support/cut_run_test_case"
require "support/version_packages_test_case"

class CutPackagesTestCase < CutRunTestCase
  # Two gems, whose invoice/v0.4.0 and receipt/v1.3.0 the run's commit would
  # release.
  INVOICE = VersionPackagesTestCase::INVOICE_GEM
  RECEIPT = VersionPackagesTestCase::RECEIPT_GEM
  STANDING = BillingRepository::HELD

  private

  def billing(settings = VersionPackagesTestCase::PACKAGES, receipt = "1.2.0", **state)
    stated = { [".config/cutter.yml", SHA] => settings, [INVOICE, SHA] => ruby("0.3.2"),
               [RECEIPT, SHA] => ruby(receipt) }
    tags = STANDING.fetch(:tags).except("invoice/v0.4.0")
    @github = FakeGitHub.new(**STANDING, tags:, files: STANDING.fetch(:files).merge(stated), **state)
  end
end
