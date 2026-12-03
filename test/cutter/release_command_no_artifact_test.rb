# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandNoArtifactTest < CommandTestCase
  # The download step is skipped for no artifact, so no folder exists.
  NOTHING_DOWNLOADED = { "CUTTER_ARTIFACT" => "", "CUTTER_ARTIFACT_PATH" => "/no/such/folder" }.freeze

  def test_succeeds_when_it_publishes_a_release_with_no_files
    assert_equal 0, run_with(NOTHING_DOWNLOADED)
  end

  def test_publishes_the_release_with_no_files_and_no_checksums
    run_with(NOTHING_DOWNLOADED)

    assert_equal [{}], github.published.map(&:assets)
  end

  def test_publishes_the_changelogs_notes
    run_with(NOTHING_DOWNLOADED)

    assert_match(/\A### Added\n/, github.published.fetch(0).notes)
  end

  def test_sets_the_outputs_of_what_it_published
    run_with(NOTHING_DOWNLOADED)

    assert_equal "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\npublished=true\nrecord=true\n", outputs
  end

  def test_asks_github_nothing_about_an_artifact
    run_with(NOTHING_DOWNLOADED)

    refute_includes github.requests, :artifact_uploaded?
  end

  def test_publishes_no_file_that_it_finds_where_an_artifact_would_be
    run_with("CUTTER_ARTIFACT" => "")

    assert_equal [{}], github.published.map(&:assets)
  end

  def test_stops_for_a_named_artifact_that_holds_no_file
    status = run_with("CUTTER_ARTIFACT_PATH" => "/no/such/folder")

    assert_equal [1, "::error::this run uploaded no artifact named release\n"], [status, annotations]
  end

  def test_publishes_nothing_for_a_named_artifact_that_holds_no_file
    run_with("CUTTER_ARTIFACT_PATH" => "/no/such/folder")

    assert_empty github.published
  end
end
