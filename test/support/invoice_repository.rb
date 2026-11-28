# frozen_string_literal: true

require "support/invoice_changelog"
require "support/step_environment"

# What acme/invoice holds when Cutter releases v0.4.0 of it: v0.3.2,
# released, on the commit RELEASED, and after it on trunk the commit
# TAGGED, StepEnvironment::SHA, tagged v0.4.0, with InvoiceChangelog's
# changelog at each.
module InvoiceRepository
  RELEASED = "3a1b2c0#{'0' * 33}".freeze
  TAGGED = StepEnvironment::SHA

  # The state of a FakeGitHub for acme/invoice.
  HELD = { trunk: [RELEASED, TAGGED], tags: { "v0.3.2" => RELEASED, "v0.4.0" => TAGGED }, releases: ["v0.3.2"],
           files: { ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
                    ["CHANGELOG.md", TAGGED] => InvoiceChangelog::TAGGED } }.freeze

  # The state once v0.4.0 is published and trunk's tip is still the tagged
  # commit, whose changelog has no heading for v0.4.0.
  UNRECORDED = HELD.merge(
    releases: ["v0.3.2", "v0.4.0"], files: HELD.fetch(:files).merge(["CHANGELOG.md", "trunk"] => InvoiceChangelog::TAGGED)
  ).freeze

  # The state once the record commit of v0.4.0 is on trunk.
  RECORDED = UNRECORDED.merge(
    files: UNRECORDED.fetch(:files).merge(["CHANGELOG.md", "trunk"] => InvoiceChangelog::RECORDED)
  ).freeze
end
