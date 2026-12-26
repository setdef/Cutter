# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedElsewhereTest < UntaggedTestCase
  def test_releases_without_an_app_a_commit_whose_workflow_files_only_another_branchs_tip_has
    held(differing: :elsewhere)
    run_untagged({ "CUTTER_DEFAULT_BRANCH" => "stable" })

    assert_equal [[:run], ["v0.4.0"]], [github.created.map(&:token), github.published.map(&:tag)]
  end

  def test_tags_with_the_runs_token_where_github_takes_it_though_there_is_an_app
    held(differing: :elsewhere, app: true)
    run_untagged({ "CUTTER_DEFAULT_BRANCH" => "stable" })

    assert_equal [[:run], false], [github.created.map(&:token), github.requests.include?(:minted)]
  end
end
