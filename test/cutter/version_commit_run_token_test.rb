# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_commit_test_case"

class VersionCommitRunTokenTest < VersionCommitTestCase
  include IssueChanges

  # A run for trunk once stable is the default branch.
  STABLE = { "CUTTER_DEFAULT_BRANCH" => "stable" }.freeze

  def test_pushes_with_the_runs_token_where_github_takes_it_whatever_the_workflow_files
    behind(differing: true, app: true)
    run_untagged(STABLE)

    assert_equal [[:run], [%w[ci.yml trunk]]], [checkout.pushed.map(&:credentials), started]
  end

  def test_never_pushes_with_the_apps_token_past_a_refusal_where_the_workflow_files_are_the_default_branchs
    behind(app: true)
    answer_pushes(FakeCheckout::WORKFLOWS)
    run_untagged({ **STABLE, "CUTTER_ISSUES" => "true" })

    assert_equal [["Cutter can't finish the release of `v0.4.0`"], []], [filed_titles, checkout.pushed]
  end

  def test_asks_with_the_runs_token_again_after_a_lost_race
    behind(differing: true, app: true)
    answer_pushes(FakeCheckout::WORKFLOWS, FakeCheckout::LOST)
    run_untagged(STABLE)

    assert_equal [[:run], [%w[ci.yml trunk]]], [checkout.pushed.map(&:credentials), started]
  end
end
