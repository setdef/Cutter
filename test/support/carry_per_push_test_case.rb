# frozen_string_literal: true

require "support/carry_step_test_case"

class CarryPerPushTestCase < CarryStepTestCase
  SETTINGS = "#{POLICY}build-cop:\n  per-push-workflow: per-push.yml\n".freeze
  HELD = CarryStepTestCase::HELD.merge(settings: SETTINGS).freeze
  BOTH = %w[ci.yml per-push.yml].map { FakeLines::Started.new(it, "release/1.0") }.freeze
  UNTESTED = { "release/1.0" => :untested }.freeze

  def initialize(name)
    super
    hold
  end

  private

  def hold(**) = @github = FakeLines.new(**HELD, **)
end
