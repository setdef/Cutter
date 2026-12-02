# frozen_string_literal: true

require "support/billing_repository"
require "support/command_test_case"

class PackageCommandTestCase < CommandTestCase
  # The variables of a run for the invoice gem's tag, in a repository of two
  # gems.
  VARIABLES = { "GITHUB_REF_NAME" => "invoice/v0.4.0", "CUTTER_PACKAGES" => BillingRepository::PACKAGES }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**BillingRepository::HELD, jobs: PASSED)
  end

  private

  def github_with(**state) = @github = FakeGitHub.new(**BillingRepository::HELD, jobs: PASSED, **state)

  def run_with(overrides = {}) = super(VARIABLES.merge(overrides))
end
