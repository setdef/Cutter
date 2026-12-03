# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedNoArtifactTest < UntaggedTestCase
  # The download step is skipped for no artifact, so no folder exists.
  NOTHING_DOWNLOADED = { "CUTTER_ARTIFACT" => "", "CUTTER_ARTIFACT_PATH" => "/no/such/folder" }.freeze

  def test_publishes_the_release_of_the_tag
    assert_equal [0, ["v0.4.0"]], [run_untagged(NOTHING_DOWNLOADED), github.published.map(&:tag)]
  end

  def test_publishes_the_release_with_no_files
    run_untagged(NOTHING_DOWNLOADED)

    assert_equal [{}], github.published.map(&:assets)
  end

  def test_tags_the_commit_as_it_does_with_an_artifact
    run_untagged(NOTHING_DOWNLOADED)

    assert_equal [FakeTags::Created.new("v0.4.0", SHA, :run)], github.created
  end
end
