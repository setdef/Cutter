# frozen_string_literal: true

require "support/version_packages_test_case"

class MixedPackagesTestCase < VersionPackagesTestCase
  # The receipt gem's version file states the version its changelog calls
  # for, and the invoice gem's doesn't.
  STATED = { INVOICE_GEM => %(VERSION = "0.3.2"\n), RECEIPT_GEM => %(VERSION = "1.3.0"\n) }.freeze
  WRITTEN = ["chore: write invoice/v0.4.0 into the version files"].freeze

  def initialize(name)
    super
    stand(STATED)
  end

  private

  def release(overrides = {}) = run_packages(%w[invoice/v0.4.0 receipt/v1.3.0], overrides)

  def released = github.published.map(&:tag)
end
