# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandRunTest < PrepareTestCase
  def test_files_an_issue_for_a_missing_trunk_from_a_run_for_any_branch
    held({ ".config/cutter.yml" => "trunk: main\n" })
    prepare("GITHUB_REF_NAME" => "feature")

    assert_equal ["Cutter can't find your main branch"], tracker.changes.map(&:title)
    refute_includes summary, "a run for a release branch"
  end

  def test_gives_the_runs_commit_on_any_other_branch
    prepare("GITHUB_REF_NAME" => "bisect/4f2a9c1", "GITHUB_SHA" => RELEASED)

    assert_equal [RELEASED, 0], [outputs.fetch("commit"), checkout.fetches]
  end

  def test_gives_the_runs_commit_for_a_pull_request
    prepare("GITHUB_EVENT_NAME" => "pull_request", "GITHUB_REF_NAME" => "3/merge", "GITHUB_SHA" => RELEASED)

    assert_equal [RELEASED, ""], outputs.values_at("commit", "version")
  end

  def test_gives_a_run_that_releases_nothing_by_its_event_the_runs_commit
    %w[schedule merge_group pull_request_target].each do |event|
      assert_equal 0, prepare("GITHUB_EVENT_NAME" => event), summary
      assert_left_alone("This run releases nothing, since its event is #{event}.")
      assert_empty tracker.changes
    end
  end

  def test_fails_for_settings_that_cutter_cant_use
    held({ ".config/cutter.yml" => "changelog: 1\n" })

    assert_equal 1, prepare
    assert_includes summary, "changelog is not a string"
  end

  def test_releases_nothing_and_files_an_issue_when_trunk_is_not_there
    held({ ".config/cutter.yml" => "trunk: main\n" })
    prepare("GITHUB_REF_NAME" => "release/1.0", "CUTTER_DEFAULT_BRANCH" => "")

    assert_equal ["Cutter can't find your main branch"], tracker.changes.map(&:title)
  end
end
