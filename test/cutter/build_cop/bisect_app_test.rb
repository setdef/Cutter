# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectAppTest < BisectTestCase
  WORKFLOW = [".github/workflows/ci.yml"].freeze

  def initialize(name)
    super
    hold(app: true, files: { THIRD.sha => WORKFLOW })
  end

  def test_bisects_a_batch_with_a_commit_that_changes_a_workflow_file_with_an_app
    assert_equal [["bisect", "", "2"], "with the GitHub App's token"],
                 [outputs, decision.summary[/with the GitHub App's token/]]
  end

  def test_pushes_the_branch_with_the_apps_token_and_starts_ci_with_the_runs
    assert_equal [FakeCI::AppCreated, FakeCI::Started], taken.map(&:class)
  end

  def test_bisects_a_batch_when_a_later_commit_changes_a_workflow_file
    later = commit("ci")
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE, later], files: { later.sha => WORKFLOW })

    assert_equal FakeCI::AppCreated.new(BRANCHES.fetch(SECOND), SECOND.sha), taken.first
  end

  def test_pushes_the_branch_with_the_runs_token_for_a_batch_with_no_workflow_change
    hold(files: {})

    assert_kind_of FakeCI::Created, taken.first
  end

  def test_deletes_the_branches_with_the_runs_token_once_it_finds_the_commit
    failing(SECOND)
    passing(FIRST)
    deleted = branched(FIRST, SECOND)

    assert_equal deleted, taken.grep(FakeCI::Deleted)
  end

  private

  def taken
    decision.take(live)
    github.changes
  end
end
