# frozen_string_literal: true

require "support/build_cop_command_test_case"
require "support/per_push_test_case"

class PerPushCommandTestCase < BuildCopCommandTestCase
  PER_PUSH = { "CUTTER_PER_PUSH_WORKFLOW" => "per-push.yml" }.freeze
  # The per-push workflow failed twice on BROKE, after it passed on PASSED.
  RED = [PerPushTestCase.again(12, BROKE, "failure"), PerPushTestCase.ci_run(11, PASSED, "success")].freeze

  def initialize(name)
    super
    hold(jobs: { 2 => [TEST], 12 => [TEST] }, pushes: { "per-push.yml" => { "trunk" => RED } })
  end
end
