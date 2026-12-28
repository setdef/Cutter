# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/live"
require "cutter/build_cop/idle"
require "cutter/build_cop/workflows"

class BuildCopUntestedRevertTest < BuildCopTestCase
  REVERT = commit("revert", "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")

  def initialize(name)
    super
    hold(trunk: [PASSED, BROKE, REVERT])
  end

  def test_starts_ci_on_a_tip_that_no_run_tests
    assert_equal [nil, [FakeCI::Started.new("ci.yml", "trunk")]], [take(live), github.changes]
  end

  def test_says_why_it_starts_ci
    short = REVERT.short

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed, and trunk holds #{short}, which reverts a commit it " \
                 "tested, so the build cop reverts nothing. No CI run tests #{short}, the tip of trunk, so it starts " \
                 "CI there.", decision.summary
  end

  def test_leaves_alone_a_branch_whose_tip_has_a_run
    hold(runs: [ci_run(3, REVERT, nil), *RUNS])

    assert_equal [nil, []], [take(live), github.changes]
  end

  def test_starts_nothing_without_revert
    assert_equal [nil, []], [take(Cutter::BuildCop::Idle.new), github.changes]
  end

  private

  def take(hands) = decision.take(hands)

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", "lint.yml"), :app)
end
