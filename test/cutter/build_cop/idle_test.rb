# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/idle"

class BuildCopIdleTest < BuildCopTestCase
  IDLE = Cutter::BuildCop::Idle.new

  def test_pushes_nothing_and_starts_nothing_for_a_revert
    assert_equal [nil, [], []], [decision.take(IDLE), clones.events.grep(Symbol), github.changes]
  end

  def test_runs_nothing_again
    hold(runs: [ci_run(2, BROKE, "failure"), RUNS.last])

    assert_equal [nil, []], [decision.take(IDLE), github.changes]
  end

  def test_says_it_changed_nothing
    assert_equal "With `revert: false`, the build cop changed nothing: each step below is what it would take.",
                 IDLE.summary
  end
end
