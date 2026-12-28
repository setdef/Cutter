# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandRunTest < ReleaseCommandTestCase
  def test_does_nothing_in_a_run_for_a_pull_request
    assert_equal 0, release({ "GITHUB_EVENT_NAME" => "pull_request" })
    assert_nothing_out("Cutter does nothing in a run for a pull request.")
  end

  def test_fails_in_a_run_for_another_event
    assert_equal 1, release({ "GITHUB_EVENT_NAME" => "schedule" })
    assert_nothing_out("this workflow runs for a branch or a tag, not for schedule")
  end

  def test_fails_for_settings_that_cutter_cant_use
    held(files: { [".config/cutter.yml", RELEASED] => "changelog: 1\n" })

    assert_equal 1, release
    assert_nothing_out("changelog is not a string")
  end

  def test_has_the_job_run_again_when_github_cant_be_asked
    held(problem: "no token")

    assert_equal 1, release
    assert_equal "github", outputs.fetch("failure")
    assert_nothing_out("no token")
  end

  def test_releases_nothing_from_a_branch_that_somebody_deleted
    assert_equal 0, release({ "GITHUB_REF_NAME" => "release/0.4" })
    assert_nothing_out("release/0.4 is gone, so this run releases nothing.")
  end
end
