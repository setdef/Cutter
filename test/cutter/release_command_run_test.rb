# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandRunTest < ReleaseCommandTestCase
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
