# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandPullRequestTest < CommandTestCase
  PULL_REQUEST = { "GITHUB_EVENT_NAME" => "pull_request", "GITHUB_REF_TYPE" => "branch",
                   "GITHUB_REF_NAME" => "7/merge" }.freeze

  def test_passes_asking_github_nothing_and_says_that_it_does_nothing
    status = run_with(PULL_REQUEST)
    message = "Cutter does nothing in a run for a pull request.\n"

    assert_equal [0, [], ["::notice::#{message}", message, "published=false\nrecord=false\n"]],
                 [status, github.requests, [annotations, summary, outputs]]
  end
end
