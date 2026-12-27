# frozen_string_literal: true

require "support/billing_repository"
require "support/reverted_trunk"
require "support/version_commit_test_case"

class VersionPackagesTestCase < VersionCommitTestCase
  # acme/invoice's two gems, each declaring its version file, whose
  # invoice/v0.4.0 and receipt/v1.3.0 trunk's commit 4f2a9c1 would release.
  INVOICE_GEM = "gems/invoice/lib/invoice/version.rb"
  RECEIPT_GEM = "gems/receipt/lib/receipt/version.rb"
  PACKAGES = <<~YAML.freeze
    packages:
      - prefix: invoice/
        changelog: #{BillingRepository::INVOICE}
        version-files: [{path: #{INVOICE_GEM}, kind: version.rb}]
      - prefix: receipt/
        changelog: #{BillingRepository::RECEIPT}
        version-files: [{path: #{RECEIPT_GEM}, kind: version.rb}]
  YAML

  # A revert, on trunk after the run's commit, of what that one changed in
  # the invoice gem.
  REVERTED = { trunk: [*BillingRepository::HELD.fetch(:trunk), RevertedTrunk::REVERT],
               changed: { SHA => [INVOICE_GEM] },
               messages: { RevertedTrunk::REVERT => RevertedTrunk.reverting(SHA) } }.freeze

  def initialize(name)
    super
    stating(version("0.3.2"))
  end

  private

  def stating(invoice)
    stated = { INVOICE_GEM => invoice, RECEIPT_GEM => version("1.2.0") }
    held = BillingRepository::HELD
    @github = FakeGitHub.new(**held, tags: held.fetch(:tags).except("invoice/v0.4.0"), files: files(stated),
                                     jobs: PASSED)
    tip(stated)
  end

  def files(stated)
    declared = { [".config/cutter.yml", SHA] => PACKAGES }
    BillingRepository::HELD.fetch(:files).merge(declared, stated.transform_keys { [it, SHA] })
  end
end
