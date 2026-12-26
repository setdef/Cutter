# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/refused_try"

class BuildCopBisectAppTest < BisectTestCase
  include RefusedTry

  WORKFLOW = [".github/workflows/ci.yml"].freeze

  def initialize(name)
    super
    hold(app: true, files: { THIRD.sha => WORKFLOW })
  end

  def test_says_that_it_pushes_with_the_apps_token_where_github_refuses_the_runs
    assert_includes decision.summary, "pushes `#{BRANCHES.fetch(SECOND)}` (with the GitHub App's token where GitHub " \
                                      "refuses the run's) and starts CI there"
  end

  def test_pushes_the_branch_with_the_apps_token_once_github_refused_the_runs_and_starts_ci_with_the_runs
    forbid(:create_branch)

    assert_equal [FakeCI::AppCreated, FakeCI::Started], taken.map(&:class)
  end

  def test_bisects_a_batch_when_a_later_commit_changes_a_workflow_file
    later = commit("ci")
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE, later], files: { later.sha => WORKFLOW })
    forbid(:create_branch)

    assert_equal FakeCI::AppCreated.new(BRANCHES.fetch(SECOND), SECOND.sha), taken.first
  end

  def test_pushes_the_branch_with_the_runs_token_where_github_takes_it
    assert_kind_of FakeCI::Created, taken.first
  end

  def test_takes_no_apps_token_past_a_refusal_for_a_batch_with_no_workflow_change
    hold(files: {})
    forbid(:create_branch)

    assert_raises(Cutter::GitHub::Rejected) { decision.take(live) }
  end

  def test_deletes_the_branches_with_the_runs_token_once_it_finds_the_commit
    failing(SECOND)
    passing(FIRST)
    deleted = branched(FIRST, SECOND)

    assert_equal deleted, taken.grep(FakeCI::Deleted)
  end
end
