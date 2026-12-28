# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandEventsTest < PrepareTestCase
  def test_gives_a_run_that_releases_nothing_by_its_event_the_runs_commit
    %w[schedule merge_group pull_request_target].each do |event|
      assert_equal 0, prepare("GITHUB_EVENT_NAME" => event), summary
      assert_left_alone("This run releases nothing, since its event is #{event}.")
      assert_empty tracker.changes
    end
  end
end
