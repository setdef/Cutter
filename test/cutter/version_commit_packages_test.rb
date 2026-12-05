# frozen_string_literal: true

require "test_helper"
require "support/billing_repository"
require "support/version_commit_test_case"

class VersionCommitPackagesTest < VersionCommitTestCase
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

  def initialize(name)
    super
    held = BillingRepository::HELD
    stated = { INVOICE_GEM => version("0.3.2"), RECEIPT_GEM => version("1.2.0") }
    files = held.fetch(:files).merge([".config/cutter.yml", SHA] => PACKAGES, **stated.transform_keys { [it, SHA] })
    @github = FakeGitHub.new(**held, tags: held.fetch(:tags).except("invoice/v0.4.0"), files:, jobs: PASSED)
    tip(stated)
  end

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
