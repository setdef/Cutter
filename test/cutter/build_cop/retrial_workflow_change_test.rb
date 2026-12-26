# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "support/refused_try"

class BuildCopRetrialWorkflowChangeTest < RetrialTestCase
  # A commit after the red one changes a workflow file, so the commit before
  # the red one may have a workflow file that no branch's tip has.
  include RefusedTry

  LATER = commit("ci")

  def initialize(name)
    super
    failed_once
    never_tried
    hold(trunk: [PASSED, BROKE, LATER], files: { LATER.sha => [".github/workflows/ci.yml"] })
  end

  def test_tries_the_commit_before_with_the_runs_token_where_github_takes_the_branch
    assert_equal [*STARTED, FakeCI::Rerun.new(2)], taken
  end

  def test_only_reruns_where_github_refuses_the_branch_and_there_is_no_app
    forbid(:create_branch)

    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_pushes_the_branch_with_the_apps_token_once_github_refused_the_runs
    hold(app: true)
    forbid(:create_branch)

    assert_equal FakeCI::AppCreated.new(BRANCH, PASSED.sha), taken.first
  end

  def test_takes_no_apps_token_for_a_refusal_with_another_status
    hold(app: true)
    refuse(:create_branch)

    assert_equal [FakeCI::Rerun.new(2)], taken
  end
end
