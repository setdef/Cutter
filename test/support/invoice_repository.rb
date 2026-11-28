# frozen_string_literal: true

require "support/step_environment"

# What acme/invoice holds when Cutter releases v0.4.0 of it: the tagged
# commit, StepEnvironment::SHA, on trunk.
module InvoiceRepository
  TAGGED = StepEnvironment::SHA

  # The state of a FakeGitHub for acme/invoice.
  HELD = { trunk: [TAGGED] }.freeze
end
