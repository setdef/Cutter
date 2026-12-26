# frozen_string_literal: true

require "test_helper"
require "support/workflow_revert_test_case"
require "cutter/build_cop/idle"

class BuildCopAppRevertTakeTest < WorkflowRevertTestCase
  def initialize(name)
    super
    hold(app: true)
  end

  def test_pushes_with_the_apps_token_once_github_refused_the_runs_and_starts_no_ci
    refuse

    assert_equal [["revert", nil], %i[push app_push], []], [taken, pushes, github.changes]
  end

  def test_says_why_it_pushed_with_the_apps_token
    refuse
    taken

    assert_match(/pushes the revert to trunk with the GitHub App's token, since it changes a workflow file and GitHub /,
                 last.decision.summary)
  end

  def test_pushes_with_the_runs_token_where_github_takes_it_and_starts_ci
    assert_equal [["revert", nil], [:push], [FakeCI::Started.new("ci.yml", "trunk")]], [taken, pushes, github.changes]
  end

  def test_leaves_a_push_that_lost_a_race_to_the_next_run
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later.new("trunk moved"))

    assert_equal [["revert", "trunk moved"], [:push]], [taken, pushes]
  end

  def test_takes_no_apps_token_past_a_refusal_for_a_commit_that_changes_no_workflow_file
    hold(files: {})
    refuse

    assert_equal [["revert", FakeClones::WORKFLOWS], [:push]], [taken, pushes]
  end

  def test_pushes_nothing_without_revert
    assert_equal [nil, []], [decision.take(Cutter::BuildCop::Idle.new), pushes]
  end
end
