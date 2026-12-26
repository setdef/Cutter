# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/build_cop_command_test_case"

class BuildCopCommandSharedBranchTest < BuildCopCommandTestCase
  # The per-push run of THIRD was flaky, so the build cop had tried its parent,
  # SECOND, on a `bisect/` branch that is still there. The CI workflow's red
  # run tested four commits, and its bisection starts at SECOND too.
  FIRST = BisectTestCase::FIRST
  SECOND = BisectTestCase::SECOND
  THIRD = BisectTestCase::THIRD
  SHARED = "bisect/#{SECOND.sha}".freeze
  INPUTS = { "CUTTER_PER_PUSH_WORKFLOW" => "per-push.yml", "CUTTER_REVERT" => "true" }.freeze

  def initialize(name)
    super
    @tried = {}
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE], pushes: { "per-push.yml" => per_push },
         attempts: { [13, 1] => Cutter::BuildCop::Attempt.new(1, "failure") })
  end

  def test_makes_a_branch_again_that_the_other_workflows_step_deleted
    hold(branches: [SHARED])
    command(INPUTS)

    assert_equal [FakeCI::Deleted.new(SHARED), FakeCI::Created.new(SHARED, SECOND.sha),
                  FakeCI::Started.new("ci.yml", SHARED)], github.changes
  end

  private

  def per_push
    { "trunk" => [ci_run(14, BROKE, "success"), again(13, THIRD, "success"), ci_run(12, SECOND, "success")],
      SHARED => [ci_run(19, SECOND, "success")] }
  end
end
