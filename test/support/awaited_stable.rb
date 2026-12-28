# frozen_string_literal: true

require "support/invoice_repository"
require "support/step_environment"

module AwaitedStable
  # A person tagged 5b0c1d2, which comes before trunk's commit 4f2a9c1, as
  # 1.0.0, and the run for the tag has published nothing.
  TAGGED = "5b0c1d2#{'0' * 33}".freeze
  TRUNK = [InvoiceRepository::RELEASED, TAGGED, StepEnvironment::SHA].freeze
  TAGS = { "v0.3.2" => InvoiceRepository::RELEASED, "v1.0.0" => TAGGED }.freeze
end
