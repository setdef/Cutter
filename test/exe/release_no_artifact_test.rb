# frozen_string_literal: true

require "test_helper"
require "support/no_artifact_run"

class ReleaseNoArtifactExecutableTest < Minitest::Test
  REPO = CannedRelease::REPO

  def test_succeeds_for_a_tag_with_no_artifact
    assert_equal 0, NoArtifactRun.without_files.status
  end

  def test_publishes_a_draft_with_no_files_and_no_checksums
    assert_equal ["POST #{REPO}/releases", "PATCH #{REPO}/releases/5"], NoArtifactRun.without_files.publishing
  end

  def test_writes_the_changelogs_new_entries_as_the_releases_notes
    draft = NoArtifactRun.without_files.requests.find { it.line == "POST #{REPO}/releases" }

    assert_match(/\A### Added\n\n- `invoice export` writes a CSV file\.\n\n### Changed\n/, draft.json["body"])
  end

  def test_asks_github_about_no_artifact
    refute(NoArtifactRun.without_files.requests.any? { it.line.include?("/artifacts") })
  end

  def test_stops_for_a_named_artifact_that_holds_no_file
    assert_equal 1, NoArtifactRun.named_but_empty.status
  end

  def test_says_that_the_run_uploaded_no_artifact_of_that_name
    written = LogLines.annotations(NoArtifactRun.named_but_empty.out)

    assert_equal "::error::this run uploaded no artifact named release\n", written
  end
end
