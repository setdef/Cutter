# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/refused_per_push"
require "support/version_per_push_test_case"

class VersionCommitPerPushTest < VersionPerPushTestCase
  include IssueChanges

  def test_starts_both_workflows_after_a_push_with_the_runs_token
    run_untagged

    assert_equal BOTH, started
  end

  def test_says_that_it_started_both
    run_untagged

    assert_includes summary, "on trunk, and started ci.yml there\nStarted per-push.yml on trunk.\n"
  end

  def test_starts_neither_after_a_push_with_the_apps_token
    held(files: FILES, differing: true, app: true)
    tip({ GEM => %(VERSION = "0.3.2"\n) }, answers: [FakeCheckout::WORKFLOWS])
    run_untagged({ "CUTTER_DEFAULT_BRANCH" => "stable" })

    assert_equal [[:app], []], [checkout.pushed.map(&:credentials), started]
  end

  def test_starts_ci_and_files_an_issue_when_github_refuses_the_per_push_workflow
    @github = RefusedPerPush.answer(FakeGitHub, 422, **HELD, jobs: PASSED, files: FILES)

    assert_equal 0, run_untagged({ "CUTTER_ISSUES" => "true" })
    assert_equal [BOTH.take(1), ["Cutter can't start the per-push workflow on `trunk`"]], [started, filed_titles]
  end
end
