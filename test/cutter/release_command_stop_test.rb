# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/tokenless_github"

class ReleaseCommandStopTest < CommandTestCase
  def test_stops_a_tag_on_a_commit_off_trunk
    @github = FakeGitHub.new(jobs: PASSED, trunk: ["b" * 40])
    run_with

    assert_equal "v0.4.0 points at 4f2a9c1, which is on no branch Cutter releases from\n", summary
  end

  def test_fails_when_a_check_stops_the_release
    assert_equal 1, run_with("GITHUB_REF_NAME" => "v0.4")
  end

  def test_fails_before_it_asks_anything_when_the_repository_has_no_token
    @github = TokenlessGitHub.new(jobs: PASSED, **InvoiceRepository::RECORDED)

    assert_equal [1, "GitHub says no\n", []], [run_with, summary, github.requests]
  end

  def test_publishes_nothing_when_a_check_stops_the_release
    run_with("GITHUB_REF_NAME" => "v0.4")

    assert_empty github.published
  end

  def test_says_why_it_stopped_in_an_error_annotation_that_github_reads_whole
    run_with("GITHUB_REF_NAME" => "v0.4%\n")

    assert_equal "::error::v0.4%25%0A is not v plus a version such as v0.4.0\n", annotations
  end

  def test_says_why_it_stopped_in_the_summary
    run_with("GITHUB_REF_NAME" => "v0.4")

    assert_equal "v0.4 is not v plus a version such as v0.4.0\n", summary
  end

  def test_says_when_the_run_uploaded_the_artifact_but_it_could_not_be_downloaded
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, artifacts: ["release"])
    run_with("CUTTER_ARTIFACT_PATH" => "no-such-folder")

    assert_equal "the artifact release could not be downloaded from this run; run the release job again\n", summary
  end

  def test_says_when_the_tag_points_at_another_commit_than_the_run_built
    run_with("GITHUB_SHA" => "1a2b3c4#{'0' * 33}")

    assert_equal "v0.4.0 now points at 4f2a9c1, not 1a2b3c4, which this run built; " \
                 "push a new tag on the commit you mean to release\n", summary
  end

  def test_says_it_published_nothing_when_it_stopped
    run_with("GITHUB_REF_NAME" => "v0.4")

    assert_equal "published=false\nrecord=false\n", outputs
  end
end
