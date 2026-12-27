# frozen_string_literal: true

require "test_helper"
require "support/billing_repository"
require "support/cut_run_test_case"
require "support/reverted_trunk"
require "support/version_packages_test_case"

class CutCommandPackagesTest < CutRunTestCase
  # Two gems, whose invoice/v0.4.0 and receipt/v1.3.0 the run's commit would
  # release.
  INVOICE = VersionPackagesTestCase::INVOICE_GEM
  RECEIPT = VersionPackagesTestCase::RECEIPT_GEM
  STANDING = BillingRepository::HELD

  def test_writes_the_version_of_every_package_in_one_commit
    billing
    cut
    message, files = written.fetch(0)

    assert_equal ["chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files", [INVOICE, RECEIPT]],
                 [message, files.keys]
  end

  def test_gives_the_commit_and_each_packages_version
    billing
    cut

    assert_equal [CUT, "", '{"invoice/":"0.4.0","receipt/":"1.3.0"}'],
                 ran.outputs.values_at("commit", "version", "versions")
  end

  def test_leaves_out_a_package_whose_change_a_later_commit_reverts
    billing(trunk: [*STANDING.fetch(:trunk), RevertedTrunk::REVERT], changed: { SHA => [INVOICE] },
            messages: { RevertedTrunk::REVERT => RevertedTrunk.reverting(SHA) })
    cut

    assert_equal ["chore: write receipt/v1.3.0 into the version files"], written.map(&:first)
    assert_equal({ "tags" => ["receipt/v1.3.0"], "cut" => CUT }, ran.recorded)
  end

  private

  def billing(**state)
    stated = { [".config/cutter.yml", SHA] => VersionPackagesTestCase::PACKAGES, [INVOICE, SHA] => ruby("0.3.2"),
               [RECEIPT, SHA] => ruby("1.2.0") }
    tags = STANDING.fetch(:tags).except("invoice/v0.4.0")
    @github = FakeGitHub.new(**STANDING, tags:, files: STANDING.fetch(:files).merge(stated), **state)
  end
end
