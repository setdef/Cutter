# frozen_string_literal: true

require "support/billing_repository"
require "support/package_patch_repository"
require "support/patch_repository"

# What a run of a patch is about: the repository it happens in, the patch's
# tag and the release before it, the changelog's path, and the packages input.
PatchScenario = Data.define(:repository, :tag, :previous, :changelog, :packages) do
  def variables = { "GITHUB_REF_NAME" => tag, "CUTTER_PACKAGES" => packages }

  def branch = repository::BRANCH

  def branches = ["trunk", branch]
end

# A repository's one project, with the patch tag v1.0.1.
PatchScenario::PROJECT = PatchScenario.new(PatchRepository, "v1.0.1", "v1.0.0", "CHANGELOG.md", "")

# A repository of two gems, with the patch tag invoice/v1.0.1 of one.
PatchScenario::PACKAGE = PatchScenario.new(PackagePatchRepository, "invoice/v1.0.1", "invoice/v1.0.0",
                                           BillingRepository::INVOICE, BillingRepository::PACKAGES)
