# frozen_string_literal: true

require "support/billing_repository"
require "support/step_environment"

module FirstTry
  # A run for trunk's commit 4f2a9c1 of acme/invoice's two gems, of which an
  # earlier try cut COMMIT, published invoice/v0.4.0 from it, and failed
  # before it tagged receipt's version.
  COMMIT = "1111111#{'0' * 33}".freeze
  HELD = { tags: { **BillingRepository::HELD.fetch(:tags), "invoice/v0.4.0" => COMMIT },
           releases: [*BillingRepository::HELD.fetch(:releases), "invoice/v0.4.0"],
           beside: { COMMIT => StepEnvironment::SHA } }.freeze
  BOTH = %w[invoice/v0.4.0 receipt/v1.3.0].freeze

  def self.commits(made)
    # Each commit's message and parents, by its SHA, from the tags it writes.
    made.transform_values { ["chore: write #{it.join(', ')} into the version files", [StepEnvironment::SHA]] }
  end

  def self.with(tags) = { **HELD, commits: commits(COMMIT => tags) }
end
