# frozen_string_literal: true

require "support/invoice_repository"

module LaterCommit
  # A commit on trunk after acme/invoice's tagged commit, which a run for
  # trunk tests once the tag's release is published.
  SHA = "5b0c1d2#{'0' * 33}".freeze
  # The variables of a run for trunk at the commit.
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "GITHUB_SHA" => SHA }.freeze

  def self.invoice(changelog)
    # acme/invoice once v0.4.0 is published, with the commit after it on
    # trunk, and `changelog` as trunk's changelog.
    held = InvoiceRepository::UNRECORDED
    held.merge(trunk: [InvoiceRepository::RELEASED, InvoiceRepository::TAGGED, SHA],
               files: held.fetch(:files).merge(["CHANGELOG.md", SHA] => InvoiceChangelog::TAGGED,
                                               ["CHANGELOG.md", "trunk"] => changelog))
  end
end
