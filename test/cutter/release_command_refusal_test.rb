# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandRefusalTest < CommandTestCase
  OTHER_EVENT = { "GITHUB_EVENT_NAME" => "pull_request", "GITHUB_REF_TYPE" => "branch",
                  "GITHUB_REF_NAME" => "7/merge" }.freeze
  DISPATCH_ON_TAG = { "GITHUB_EVENT_NAME" => "workflow_dispatch" }.freeze
  OTHER_BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "release/next" }.freeze

  def test_stops_a_run_for_another_event_and_asks_github_nothing
    assert_equal [1, []], [run_with(OTHER_EVENT), github.requests]
  end

  def test_says_which_event_it_does_not_run_for
    run_with(OTHER_EVENT)

    message = "this workflow runs for a branch or a tag, not for pull_request\n"

    assert_equal ["::error::#{message}", message, "published=false\nrecord=false\n"], [out.string, summary, outputs]
  end

  def test_stops_a_dispatch_on_a_tag_and_asks_github_nothing
    assert_equal [1, []], [run_with(DISPATCH_ON_TAG), github.requests]
  end

  def test_says_that_a_tag_is_released_by_a_push_of_it
    run_with(DISPATCH_ON_TAG)

    assert_equal [<<~MESSAGE.tr("\n", " ").strip + "\n", "published=false\nrecord=false\n"], [summary, outputs]
      v0.4.0 is released by a push of its tag, not by workflow_dispatch;
      push the tag, or rerun the run its push started
    MESSAGE
  end

  def test_releases_for_a_push_of_a_tag
    status = run_with("GITHUB_EVENT_NAME" => "push")

    assert_equal [0, "published=true\nrecord=true\n"], [status, outputs.lines.last(2).join]
  end

  def test_stops_a_run_for_a_branch_it_does_not_release_from_and_asks_github_nothing
    assert_equal [1, []], [run_with(OTHER_BRANCH), github.requests]
  end

  def test_says_which_branch_it_does_not_run_for
    run_with(OTHER_BRANCH)

    assert_equal "this workflow runs for trunk, a release/X.Y branch, or a tag, not for the branch release/next\n",
                 summary
  end
end
