# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherTest < WatcherTestCase
  def test_watches_nothing_when_no_started_run_is_going
    github = FakeWatch.new

    assert_equal [0, [], "No CI run that the run's token started is queued or in progress, so the build cop " \
                         "watches none.\n"], [watch(github), github.starts, summary]
  end

  def test_starts_the_build_cop_again_once_a_started_run_ends
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 2 })

    assert_equal [0, AGAIN, "The run [7](https://example.test/runs/7) ended, so the build cop started " \
                            "build-cop.yml on trunk again.\n"], [watch(github), github.starts, summary]
  end

  def test_watches_the_runs_of_both_workflows
    github = FakeWatch.new({ "per-push.yml" => [FakeWatch.run(8)] }, ends: { 8 => 1 },
                                                                     settings: "per-push-workflow: per-push.yml\n")
    watch(github)

    assert_equal [[8], AGAIN], [github.looks, github.starts]
  end

  def test_watches_a_trial_but_no_run_on_a_branch_it_doesnt_guard
    runs = [FakeWatch.run(7, "topic"), FakeWatch.run(8, "bisect/#{'a' * 40}")]
    github = FakeWatch.new({ "ci.yml" => runs }, ends: { 8 => 1 })
    watch(github)

    assert_equal [8], github.looks
  end

  def test_starts_the_build_cop_again_when_no_run_ended_within_the_limit
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] })

    assert_equal [0, AGAIN, "No run that the build cop watched ended within 50 minutes, so the build cop started " \
                            "build-cop.yml on trunk again, to watch on.\n"], [watch(github), github.starts, summary]
  end

  def test_shows_the_callers_names_as_text
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 })
    watch(github, "CUTTER_CALLER_WORKFLOW" => "acme/invoice/.github/workflows/*cop*.yml@refs/heads/trunk")

    assert_includes summary, "started \\*cop\\*.yml on trunk again"
  end
end
