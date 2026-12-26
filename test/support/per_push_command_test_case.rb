# frozen_string_literal: true

require "support/build_cop_command_test_case"
require "support/per_push_test_case"

class PerPushCommandTestCase < BuildCopCommandTestCase
  PER_PUSH = { "CUTTER_PER_PUSH_WORKFLOW" => "per-push.yml" }.freeze
  REVERTING = PER_PUSH.merge("CUTTER_REVERT" => "true").freeze
  Attempt = Cutter::BuildCop::Attempt
  # The per-push workflow failed twice on BROKE, after it passed on PASSED.
  RED = [PerPushTestCase.again(12, BROKE, "failure"), PerPushTestCase.ci_run(11, PASSED, "success")].freeze

  def initialize(name)
    super
    hold(jobs: { 2 => [TEST], 11 => [], 12 => [TEST] }, pushes: { "per-push.yml" => { "trunk" => RED, **TRIED } })
  end

  private

  def reported_per_push_run
    # The per-push run's third attempt was canceled, as its second was, so
    # the build cop reports the run, and takes no action on GitHub.
    pushes(PerPushTestCase.attempted(12, BROKE, Attempt.new(3, "cancelled")))
    hold(attempts: { [12, 2] => Attempt.new(2, "cancelled"), [12, 1] => Attempt.new(1, "failure") })
  end

  def pushes(run)
    passed = PerPushTestCase.ci_run(11, PASSED, "success")
    hold(pushes: { "per-push.yml" => { "trunk" => [run, passed], **TRIED } })
  end
end
