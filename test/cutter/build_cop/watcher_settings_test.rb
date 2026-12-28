# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherSettingsTest < WatcherTestCase
  def test_reads_the_file_at_the_commit_the_run_is_for
    watched = FakeWatch.new

    watch(watched)

    assert_equal [[".config/cutter.yml", StepEnvironment::SHA]], watched.read
  end

  def test_watches_the_trunk_that_the_file_names
    assert_equal [7], looks("main", "trunk: main\n")
  end

  def test_watches_the_per_push_workflow_too
    settings = "per-push-workflow: per-push.yml\n"
    watched = FakeWatch.new({ "per-push.yml" => [FakeWatch.run(8)] }, ends: { 8 => 1 }, settings:)
    watch(watched)

    assert_equal [8], watched.looks
  end

  private

  def looks(branch, settings)
    # The runs a watch looks at, of the one that is going on `branch`.
    watched = FakeWatch.following(branch, settings)
    watch(watched)
    watched.looks
  end
end
