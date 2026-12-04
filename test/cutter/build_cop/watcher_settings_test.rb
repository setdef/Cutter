# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherSettingsTest < WatcherTestCase
  def test_reads_the_file_at_the_commit_the_run_is_for
    watched = FakeWatch.new

    watch(watched)

    assert_equal [[".config/cutter.yml", StepEnvironment::SHA]], watched.read
  end

  def test_watches_the_branches_the_file_names_and_not_the_input
    settings = "build-cop: {branches: [hotfix]}\n"
    watched = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7, "hotfix")] }, ends: { 7 => 1 }, settings:)
    watch(watched, "CUTTER_BRANCHES" => "trunk")

    assert_equal [7], watched.looks
  end

  def test_watches_the_workflows_the_file_names_and_not_the_input
    settings = "build-cop: {per-push-workflow: per-push.yml}\n"
    watched = FakeWatch.new({ "per-push.yml" => [FakeWatch.run(8)] }, ends: { 8 => 1 }, settings:)
    watch(watched)

    assert_equal [8], watched.looks
  end

  def test_lists_no_run_older_than_the_days_the_file_gives_and_not_the_input
    watched = FakeWatch.new(settings: "build-cop: {days: 0.1}\n")
    watch(watched, "CUTTER_DAYS" => "3")

    assert_equal [NOW - (0.1 * 86_400)], watched.sinces.uniq
  end

  def test_takes_the_inputs_from_a_file_with_no_build_cop
    watched = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7, "hotfix")] }, ends: { 7 => 1 }, settings: "title: A\n")
    watch(watched, "CUTTER_BRANCHES" => "hotfix")

    assert_equal [7], watched.looks
  end

  def test_takes_the_defaults_for_what_the_mapping_leaves_out
    watched = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 }, settings: "build-cop: {days: 1}\n")
    watch(watched, "CUTTER_BRANCHES" => "hotfix")

    assert_equal [7], watched.looks
  end
end
