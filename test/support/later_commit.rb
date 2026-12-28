# frozen_string_literal: true

require "support/invoice_repository"
require "support/patch_repository"

module LaterCommit
  # A commit on trunk after acme/invoice's tagged commit, which a run for
  # trunk tests once the tag's release is published.
  SHA = "5b0c1d2#{'0' * 33}".freeze
  # The variables of a run for trunk at the commit.
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "GITHUB_SHA" => SHA }.freeze
  # A commit on release/1.0 after v1.0.1's, and the variables of a run for
  # the branch at it.
  PATCH_SHA = "9e9e9e9#{'0' * 33}".freeze
  RELEASE_BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => PatchRepository::BRANCH,
                     "GITHUB_SHA" => PATCH_SHA }.freeze

  def self.invoice(changelog)
    # acme/invoice once v0.4.0 is published, with the commit after it on
    # trunk, and `changelog` as trunk's changelog.
    held = InvoiceRepository::UNRECORDED
    held.merge(trunk: [InvoiceRepository::RELEASED, InvoiceRepository::TAGGED, SHA],
               files: held.fetch(:files).merge(["CHANGELOG.md", SHA] => InvoiceChangelog::TAGGED,
                                               ["CHANGELOG.md", "trunk"] => changelog))
  end

  def self.patch(changelog)
    # acme/invoice once v1.0.1 is published on release/1.0, with the commit
    # after it on the branch, and `changelog` as trunk's changelog.
    held = PatchRepository::HELD
    held.merge(releases: %w[v1.0.0 v1.0.1],
               branches: { PatchRepository::BRANCH => [*held.fetch(:branches).fetch(PatchRepository::BRANCH),
                                                       PATCH_SHA] },
               files: held.fetch(:files).merge(["CHANGELOG.md", PATCH_SHA] => PatchChangelog::TAGGED,
                                               ["CHANGELOG.md", "trunk"] => changelog))
  end
end
