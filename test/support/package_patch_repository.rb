# frozen_string_literal: true

require "support/billing_repository"
require "support/patch_changelog"
require "support/step_environment"

module PackagePatchRepository
  # acme/invoice's invoice gem once 1.0.0 is out and trunk has moved on: the
  # fix to `invoice void` is tagged invoice/v1.0.1 on that gem's release
  # branch.
  RELEASED = "1a0b0c0#{'0' * 33}".freeze
  TAGGED = StepEnvironment::SHA
  BRANCH = "invoice/release/1.0"

  # The state of a FakeGitHub for it.
  HELD = { trunk: [RELEASED, "7c1e5ab#{'0' * 33}"], branches: { BRANCH => [RELEASED, TAGGED] },
           tags: { "invoice/v1.0.0" => RELEASED, "invoice/v1.0.1" => TAGGED }, releases: ["invoice/v1.0.0"],
           files: { [BillingRepository::INVOICE, RELEASED] => PatchChangelog::RELEASED,
                    [BillingRepository::INVOICE, TAGGED] => PatchChangelog::TAGGED } }.freeze

  # The same before anyone pushes the tag of the fix.
  UNTAGGED = HELD.merge(tags: HELD.fetch(:tags).except("invoice/v1.0.1")).freeze
end
