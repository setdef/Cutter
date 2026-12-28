# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"
require "cutter/build_cop/live"
require "cutter/build_cop/idle"
require "cutter/build_cop/workflows"

class BuildCopPerPushUntestedRevertTest < PerPushTestCase
  REVERT = commit("revert", "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")

  def initialize(name)
    super
    hold(trunk: [BEFORE, PASSED, BROKE, REVERT])
  end

  def test_starts_the_per_push_workflow_for_its_own_red_run
    workflows = Cutter::BuildCop::Workflows.new("ci.yml", "lint.yml")
    result = decision.take(Cutter::BuildCop::Live.new(github, workflows, :app))

    assert_equal [nil, [FakeCI::Started.new("lint.yml", "trunk")]], [result, github.changes]
  end

  def test_says_that_it_starts_the_per_push_workflow
    assert_includes decision.summary, "No per-push run tests #{REVERT.short}, the tip of trunk, so it starts the " \
                                      "per-push workflow there."
  end

  def test_starts_nothing_without_revert
    assert_equal [nil, []], [decision.take(Cutter::BuildCop::Idle.new), github.changes]
  end
end
