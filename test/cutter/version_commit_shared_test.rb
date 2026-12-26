# frozen_string_literal: true

require "test_helper"
require "support/version_packages_test_case"

class VersionCommitSharedTest < VersionPackagesTestCase
  # A file in which another gem pins both of acme/invoice's.
  NEEDS = "gems/report/needs.yml"
  PINS = %(invoice: "0.3.2"\nreceipt: "1.2.0"\ntax: "1.2.0"\n)
  SHARED = %(version-files: [{paths: gems/*/needs.yml, before: '{package}: "', after: '"'}]\n)

  def test_writes_each_packages_version_into_the_pins_one_entry_covers
    pin
    run_untagged({}, record: { tags: [] })

    assert_equal([%(invoice: "0.4.0"\nreceipt: "1.3.0"\ntax: "1.2.0"\n)], checkout.pushed.map { it.files[NEEDS] })
  end

  private

  def pin
    stated = { INVOICE_GEM => version("0.3.2"), RECEIPT_GEM => version("1.2.0"), NEEDS => PINS }
    files = files(stated).merge([".config/cutter.yml", SHA] => "#{PACKAGES}#{SHARED}")
    held = BillingRepository::HELD
    @github = FakeGitHub.new(**held, tags: held.fetch(:tags).except("invoice/v0.4.0"), files:, jobs: PASSED)
    tip(stated)
  end
end
