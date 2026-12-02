# frozen_string_literal: true

require "support/invoice_changelog"
require "support/step_environment"

module BillingRepository
  INVOICE_RELEASED = "3a1b2c0#{'0' * 33}".freeze
  INVOICE = "gems/invoice/CHANGELOG.md"
  RECEIPT = "gems/receipt/CHANGELOG.md"

  # The packages input of a repository of two gems, each tagged with a prefix
  # of its own.
  PACKAGES = "invoice/ #{INVOICE}\nreceipt/ #{RECEIPT}\n".freeze

  # The state of a FakeGitHub for acme/invoice, which holds two gems. The
  # receipt gem's release is of a higher version than the invoice gem's, and
  # came after it.
  HELD = {
    trunk: [INVOICE_RELEASED, "5c3d4e0#{'0' * 33}", StepEnvironment::SHA],
    tags: { "invoice/v0.3.2" => INVOICE_RELEASED, "receipt/v1.2.0" => "5c3d4e0#{'0' * 33}",
            "invoice/v0.4.0" => StepEnvironment::SHA },
    releases: ["invoice/v0.3.2", "receipt/v1.2.0"],
    files: { [INVOICE, INVOICE_RELEASED] => InvoiceChangelog::RELEASED,
             [INVOICE, StepEnvironment::SHA] => InvoiceChangelog::TAGGED,
             [RECEIPT, StepEnvironment::SHA] => "## [Unreleased]\n\n### Added\n\n- `receipt print` prints it.\n" }
  }.freeze
end
