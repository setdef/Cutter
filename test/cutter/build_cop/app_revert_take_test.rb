# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/idle"
require "cutter/build_cop/live"
require "cutter/build_cop/workflows"

class BuildCopAppRevertTakeTest < BuildCopTestCase
  def initialize(name)
    super
    hold(app: true, files: { BROKE.sha => [".github/workflows/ci.yml"] })
  end

  def test_pushes_the_revert_with_the_apps_token_and_starts_no_ci
    assert_equal [nil, [:app_push], []], [decision.take(live), pushes, github.changes]
  end

  def test_says_why_the_push_with_the_apps_token_didnt_land
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later.new("trunk moved"))

    assert_equal ["trunk moved", [:app_push]], [decision.take(live).to_s, pushes]
  end

  def test_pushes_with_the_runs_token_a_commit_that_changes_no_workflow_file
    hold(files: {})
    decision.take(live)

    assert_equal [[:push], [FakeCI::Started.new("ci.yml", "trunk")]], [pushes, github.changes]
  end

  def test_pushes_nothing_without_revert
    assert_equal [nil, []], [decision.take(Cutter::BuildCop::Idle.new), pushes]
  end

  private

  def pushes = clones.events.grep(Symbol)

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", nil), :app)
end
