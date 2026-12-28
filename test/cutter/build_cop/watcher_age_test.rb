# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherAgeTest < WatcherTestCase
  def test_lists_only_runs_created_within_the_last_6_hours
    github = FakeWatch.new
    watch(github)

    assert_equal [NOW - (6 * 3600)], github.sinces.uniq
  end
end
