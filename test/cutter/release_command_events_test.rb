# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandEventsTest < ReleaseCommandTestCase
  def test_passes_and_releases_nothing_in_a_run_that_releases_nothing_by_its_event
    %w[pull_request schedule merge_group pull_request_target].each do |event|
      assert_equal 0, release({ "GITHUB_EVENT_NAME" => event }), summary
      assert_nothing_out("This run releases nothing, since its event is #{event}.")
      assert_equal [[], []], [started, tracker.changes]
    end
  end
end
