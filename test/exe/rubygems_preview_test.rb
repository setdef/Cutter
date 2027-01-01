# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/built_gem_file"
require "support/rubygems_run"

class RubyGemsPreviewExeTest < Minitest::Test
  FILES = { "invoice-1.2.0.gem" => BuiltGemFile.of("invoice", "1.2.0") }.freeze

  def test_says_what_it_would_publish_in_a_run_that_released_nothing
    assert_equal [0, "Cutter would publish invoice-1.2.0.gem to RubyGems.org.\n"], ended("gems")
  end

  def test_says_nothing_to_a_caller_who_gives_no_artifact
    assert_equal [0, ""], ended("")
  end

  def test_says_that_it_couldnt_download_what_it_would_publish
    said = "Cutter can't tell what it would publish to RubyGems.org: the artifact gems could not be downloaded from " \
           "this run\n"

    assert_equal [0, said], ended("gems", "failure")
  end

  private

  def ended(artifact, download = "success")
    ArtifactFolder.open(FILES) do |path|
      given = { "CUTTER_ARTIFACT" => artifact, "CUTTER_ARTIFACT_PATH" => path, "CUTTER_ARTIFACT_DOWNLOAD" => download }
      RubyGemsRun.run("{}", given) { it.on("GET /api/v1/versions/invoice.json", []) }.to_h.values_at(:status, :summary)
    end
  end
end
