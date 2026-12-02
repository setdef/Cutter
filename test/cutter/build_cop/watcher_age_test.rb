# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherAgeTest < WatcherTestCase
  def test_lists_only_runs_created_within_the_last_6_hours
    github = FakeWatch.new
    watch(github)

    assert_equal [NOW - (6 * 3600)], github.sinces.uniq
  end

  def test_lists_no_run_older_than_the_days_input_either
    github = FakeWatch.new
    watch(github, "CUTTER_DAYS" => "0.1")

    assert_equal [NOW - (0.1 * 86_400)], github.sinces.uniq
  end
end
