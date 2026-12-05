# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_commit_test_case"

class VersionCommitAppTest < VersionCommitTestCase
  include IssueChanges

  # A run for trunk once stable is the default branch, so that trunk's
  # workflow files may differ from the default branch's.
  STABLE = { "CUTTER_DEFAULT_BRANCH" => "stable" }.freeze
  APP_ISSUE = "Cutter can't release a commit whose workflow files differ from the default branch's"
  NO_KEY = "the app-id input is set, but the release step got no app-private-key secret"

  def test_pushes_with_the_apps_token_where_the_workflow_files_differ_and_starts_nothing
    differing(true)
    run_untagged(STABLE)

    assert_equal [[:app], []], [checkout.pushed.map(&:credentials), started]
  end

  def test_says_that_the_push_with_the_apps_token_starts_the_workflows
    differing(true)
    run_untagged(STABLE)

    assert_includes annotations, "into them in c0ffee1 on trunk, where the push starts your workflows\n"
  end

  def test_pushes_with_the_runs_token_on_the_default_branch_whatever_its_workflow_files
    differing(true)
    run_untagged

    assert_equal [[:run], [%w[ci.yml trunk]]], [checkout.pushed.map(&:credentials), started]
  end

  def test_writes_nothing_and_files_an_issue_without_an_app_where_the_workflow_files_differ
    differing(nil)

    assert_equal [[APP_ISSUE], 0], [filed(STABLE), checkout.fetches]
  end

  def test_warns_of_an_app_with_a_problem_and_writes_nothing
    differing(NO_KEY)
    run_untagged(STABLE)

    assert_equal [0, "::warning::#{NO_KEY}\n"], [checkout.fetches, annotations]
  end

  private

  def differing(app) = declare(version("0.3.2"), differing: true, app:)

  def filed(env)
    run_untagged(env.merge("CUTTER_ISSUES" => "true"))
    filed_titles
  end
end
