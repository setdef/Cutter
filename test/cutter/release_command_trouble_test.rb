# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandTroubleTest < ReleaseCommandTestCase
  def test_fails_for_an_outage_so_that_the_job_runs_again
    outage(502)

    assert_equal 1, release
    assert_equal ["github", []], [outputs.fetch("failure"), tracker.changes]
  end

  def test_files_an_issue_and_succeeds_when_github_refuses_the_release
    outage(422)

    assert_equal 0, release
    assert_equal ["Cutter can't finish the release of `v0.4.0`"], tracker.changes.map(&:title)
  end

  def test_tags_with_the_apps_token_what_github_refuses_the_runs
    held(differing: true, app: true)
    release

    assert_equal [:app], github.created.map(&:token)
  end

  def test_files_an_issue_when_github_refuses_the_tag_and_there_is_no_app
    held(differing: true)

    assert_equal 0, release
    assert_empty github.published
    assert_equal 1, tracker.changes.size
  end

  def test_leaves_the_release_to_a_rerun_when_few_requests_are_left
    github.allow(10)

    assert_equal 1, release
    # The build cop blames no commit for a failure of GitHub's.
    assert_equal ["github", []], [outputs.fetch("failure"), created]
  end

  private

  def outage(status)
    error = Cutter::GitHub::Error.answered("POST /repos/acme/invoice/releases", status)
    github.define_singleton_method(:publish_release) { |**| raise error }
  end
end
