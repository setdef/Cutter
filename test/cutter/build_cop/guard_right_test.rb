# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/bisected"
require "cutter/build_cop/guard"
require "support/per_push_test_case"

class BuildCopGuardRightTest < PerPushTestCase
  Workflow = Struct.new(:step) do
    def decision(_github, _clones) = step
  end

  def initialize(name)
    super
    # The per-push run's third attempt was canceled, as its second was, so
    # the build cop reports the run.
    pushes(attempted(12, BROKE, Cutter::BuildCop::Attempt.new(3, "cancelled")), ci_run(11, PASSED, "success"))
    hold(attempts: { [12, 2] => Cutter::BuildCop::Attempt.new(2, "cancelled"),
                     [12, 1] => Cutter::BuildCop::Attempt.new(1, "failure") })
  end

  def test_leaves_the_branch_red_when_the_other_step_reports_and_deletes_branches
    other = Cutter::BuildCop::Bisected.new(decision, ["bisect/#{BROKE.sha}"])

    assert_equal [true, true], steps(other).map(&:stops?)
  end

  def test_leaves_the_branch_red_when_there_is_no_other_step
    assert_equal [true], steps(nil).map(&:stops?)
  end

  private

  def steps(other)
    Cutter::BuildCop::Guard.new(Workflow.new(decision), Workflow.new(other)).turn(github, clones).decisions
  end
end
