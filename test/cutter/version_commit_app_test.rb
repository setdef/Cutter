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

  def test_gives_githubs_reason_and_what_the_app_is_for
    differing(nil)
    run_untagged(STABLE)

    assert_includes annotations, "GitHub refused the push to trunk: [remote rejected] (refusing to allow a GitHub " \
                                 "App to create or update workflow `.github/workflows/ci.yml` without " \
                                 "`workflows` permission), and the workflow files there differ from those on the " \
                                 "default branch, so Cutter writes no version files there and releases nothing: " \
                                 "give the release workflow a GitHub App with the app-id input and the " \
                                 "app-private-key secret\n"
  end

  def test_writes_nothing_and_files_an_issue_without_an_app_where_the_workflow_files_differ
    differing(nil)

    assert_equal [[APP_ISSUE], []], [filed(STABLE), checkout.pushed]
  end

  def test_warns_of_an_app_with_a_problem_and_writes_nothing
    differing(NO_KEY)
    run_untagged(STABLE)

    assert_equal [[], "::warning::#{NO_KEY}\n"], [checkout.pushed, annotations]
  end

  private

  def differing(app)
    behind(differing: true, app:)
    answer_pushes(FakeCheckout::WORKFLOWS)
  end

  def filed(env)
    run_untagged(env.merge("CUTTER_ISSUES" => "true"))
    filed_titles
  end
end
