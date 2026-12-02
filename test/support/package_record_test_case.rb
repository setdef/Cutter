# frozen_string_literal: true

require "support/billing_repository"
require "support/invoice_changelog"
require "support/record_step_test_case"

class PackageRecordTestCase < RecordStepTestCase
  INVOICE = BillingRepository::INVOICE
  RECEIPT = BillingRepository::RECEIPT
  # Recorded in turn, as the runs of two tags would be.
  TAGS = %w[invoice/v0.4.0 receipt/v1.3.0].freeze
  FILES = { INVOICE => InvoiceChangelog::TAGGED,
            RECEIPT => "## [Unreleased]\n\n### Added\n\n- `receipt print` prints it.\n" }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**BillingRepository::HELD)
    @checkout = FakeCheckout.new(FILES)
    @tag = nil
  end

  private

  def record_each = TAGS.each { |tag| record_of(tag) }

  def record_of(tag)
    @tag = tag
    record
  end

  def changelog_after(nth, path) = pushed.fetch(nth).files.fetch(path)

  def variables
    RecordStepTestCase::VARIABLES.merge("GITHUB_REF_NAME" => @tag, "CUTTER_PACKAGES" => BillingRepository::PACKAGES)
  end
end
