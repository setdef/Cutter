# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandRefusalTest < CommandTestCase
  OTHER_EVENT = { "GITHUB_EVENT_NAME" => "pull_request", "GITHUB_REF_TYPE" => "branch",
                  "GITHUB_REF_NAME" => "7/merge" }.freeze
  OTHER_BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "release/1.0" }.freeze

  def test_stops_a_run_for_another_event_and_asks_github_nothing
    assert_equal [1, []], [run_with(OTHER_EVENT), github.requests]
  end

  def test_says_which_event_it_does_not_run_for
    run_with(OTHER_EVENT)

    assert_equal ["::error::this workflow runs for a branch or a tag, not for pull_request\n",
                  "this workflow runs for a branch or a tag, not for pull_request\n", "published=false\n"],
                 [out.string, summary, outputs]
  end

  def test_stops_a_run_for_a_branch_it_does_not_release_from_and_asks_github_nothing
    assert_equal [1, []], [run_with(OTHER_BRANCH), github.requests]
  end

  def test_says_which_branch_it_does_not_run_for
    run_with(OTHER_BRANCH)

    assert_equal "this workflow runs for trunk or a tag, not for the branch release/1.0\n", summary
  end
end
