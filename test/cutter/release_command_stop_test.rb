# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandStopTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze

  def test_succeeds_for_a_branch
    assert_equal 0, run_with(BRANCH)
  end

  def test_publishes_nothing_for_a_branch_and_asks_github_nothing
    run_with(BRANCH)

    assert_empty github.requests
  end

  def test_says_it_published_nothing_for_a_branch
    run_with(BRANCH)

    assert_equal "published=false\n", outputs
  end

  def test_stops_a_tag_on_a_commit_off_trunk
    @github = FakeGitHub.new(jobs: PASSED)
    run_with

    assert_equal "v0.4.0 points at 4f2a9c1, which is on no branch Cutter releases from\n", summary
  end

  def test_fails_when_a_check_stops_the_release
    assert_equal 1, run_with("GITHUB_REF_NAME" => "v0.4")
  end

  def test_publishes_nothing_when_a_check_stops_the_release
    run_with("GITHUB_REF_NAME" => "v0.4")

    assert_empty github.published
  end

  def test_says_why_it_stopped_in_an_error_annotation_that_github_reads_whole
    run_with("GITHUB_REF_NAME" => "v0.4%\n")

    assert_equal "::error::v0.4%25%0A is not v plus a version such as v0.4.0\n", out.string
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

    assert_equal "published=false\n", outputs
  end
end
