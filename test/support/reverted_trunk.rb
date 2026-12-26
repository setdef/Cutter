# frozen_string_literal: true

require "support/invoice_repository"

module RevertedTrunk
  # The commits of acme/invoice's trunk around the run's: one before it, and
  # three after it.
  BAD = "b" * 40
  REVERT = "9d8e7f6#{'0' * 33}".freeze
  AGAIN = "e" * 40
  LAST = "c" * 40

  def self.reverting(sha) = "revert: feat: change things\n\nThis reverts commit #{sha}.\n"

  # What a FakeGitHub holds once the revert of the commit before is on trunk.
  HELD = { trunk: [InvoiceRepository::RELEASED, BAD, InvoiceRepository::TAGGED, REVERT],
           messages: { REVERT => reverting(BAD) },
           changed: { BAD => ["lib/invoice.rb"], InvoiceRepository::TAGGED => ["lib/invoice.rb"] } }.freeze

  def self.restored
    # Then once a revert of the revert is on trunk too.
    HELD.merge(trunk: [*HELD.fetch(:trunk), AGAIN],
               messages: { REVERT => reverting(BAD), AGAIN => reverting(REVERT) })
  end

  def self.reverted_again
    # Then once a revert of that one is, which takes the change back again.
    HELD.merge(trunk: [*HELD.fetch(:trunk), AGAIN, LAST],
               messages: { REVERT => reverting(BAD), AGAIN => reverting(REVERT), LAST => reverting(AGAIN) })
  end

  def self.naming(sha) = HELD.merge(messages: { REVERT => reverting(sha) })
end
