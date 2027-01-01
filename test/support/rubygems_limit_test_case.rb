# frozen_string_literal: true

require "support/rubygems_step_test_case"

class RubyGemsLimitTestCase < RubyGemsStepTestCase
  PLATFORMS = GEM.merge("invoice-1.2.0-java.gem" => "java bytes",
                        "invoice-1.2.0-x86_64-linux.gem" => "linux bytes").freeze
  RECEIPT = { "receipt-2.0.1.gem" => "receipt bytes" }.freeze
  TWO = { "invoice/v1.2.0" => PLATFORMS, "receipt/v2.0.1" => RECEIPT }.freeze

  private

  def push(releases, *answers)
    registry = FakeRegistry.new(answers)
    run_step(releases, registry, releases.keys)
    # The bytes that reached the fake RubyGems.org.
    registry.pushed
  end
end
