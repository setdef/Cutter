# frozen_string_literal: true

require "test_helper"
require "cutter/trigger"

class TriggerTest < Minitest::Test
  RUN = { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "feature/csv" }.freeze

  def self.outcome(env = {})
    Cutter::Trigger.new(RUN.merge(env)).admit(passed: heard(:passed), stopped: heard(:stopped)) { :admitted }
  end

  def self.heard(kind) = ->(message) { [kind, message] }

  def self.released_nothing(event) = [:passed, "This run releases nothing, since its event is #{event}."]

  def test_admits_a_push_to_any_branch
    assert_equal :admitted, TriggerTest.outcome
  end

  def test_passes_a_run_of_any_other_event_and_says_that_it_releases_nothing
    %w[pull_request pull_request_target merge_group schedule repository_dispatch].each do |event|
      assert_equal TriggerTest.released_nothing(event), TriggerTest.outcome("GITHUB_EVENT_NAME" => event)
    end
  end

  def test_passes_a_run_of_another_event_for_a_tag
    assert_equal TriggerTest.released_nothing("release"),
                 TriggerTest.outcome("GITHUB_EVENT_NAME" => "release", "GITHUB_REF_NAME" => "v0.4.0",
                                     "GITHUB_REF_TYPE" => "tag")
  end

  def test_stops_a_tag_by_any_event_but_push
    message = "v0.4.0 is released by a push of its tag, not by workflow_dispatch; " \
              "push the tag, or rerun the run its push started"

    assert_equal [:stopped, message],
                 TriggerTest.outcome("GITHUB_REF_NAME" => "v0.4.0", "GITHUB_REF_TYPE" => "tag",
                                     "GITHUB_EVENT_NAME" => "workflow_dispatch")
  end
end
