# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedAppTest < UntaggedTestCase
  def test_tags_nothing_where_the_workflow_files_differ_and_there_is_no_app
    held(differing: true)
    run_untagged({ "CUTTER_DEFAULT_BRANCH" => "stable" })

    assert_released_nothing_and_notes("the workflow files at 4f2a9c1 differ from those on the default branch, and " \
                                      "GitHub refuses the run's token a tag at such a commit, so Cutter releases " \
                                      "nothing from 4f2a9c1: a later commit's run releases its changes, or give " \
                                      "the release workflow a GitHub App with the app-id input and the " \
                                      "app-private-key secret")
  end

  def test_tells_a_run_for_the_default_branch_that_the_next_commit_releases_the_changes
    held(differing: true)
    run_untagged

    assert_released_nothing_and_notes("the workflow files at 4f2a9c1 differ from those on the default branch, and " \
                                      "GitHub refuses the run's token a tag at such a commit, so Cutter releases " \
                                      "nothing from 4f2a9c1: trunk is the default branch, so the next commit's " \
                                      "run releases its changes")
  end

  def test_tags_the_commit_with_the_apps_token_where_the_workflow_files_differ
    held(differing: true, app: true)
    run_untagged

    assert_equal [[FakeTags::Created.new("v0.4.0", SHA, :app)], ["v0.4.0"]],
                 [github.created, github.published.map(&:tag)]
  end

  def test_mints_nothing_where_the_workflow_files_are_the_default_branchs
    held(app: true)
    run_untagged

    assert_equal [[:run], false], [github.created.map(&:token), github.requests.include?(:minted)]
  end

  def test_releases_nothing_and_warns_for_an_app_with_a_problem_where_it_needs_one
    held(differing: true, app: "the app-id input is set, but the release step got no app-private-key secret")
    run_untagged

    assert_released_nothing_and_warns("the app-id input is set, but the release step got no app-private-key secret")
  end
end
